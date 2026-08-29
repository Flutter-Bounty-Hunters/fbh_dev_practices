import 'dart:io';
import 'package:args/args.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:path/path.dart' as p;

void main(List<String> args) async {
  final String? apiKey = Platform.environment['GEMINI_PR_REVIEW_KEY'];

  if (apiKey == null) {
    stdout.writeln(
      'Error: GEMINI_PR_REVIEW_KEY environment variable is not set.',
    );
    stdout.writeln(
      'Please run: export GEMINI_PR_REVIEW_KEY="your_api_key_here"\n',
    );
    exit(1);
  }

  final ArgParser parser = ArgParser();

  parser.addOption(
    'url',
    abbr: 'u',
    help:
        'The full GitHub Pull Request URL (e.g., https://github.com/super-editor/super-editor/pull/1234).',
  );

  parser.addOption(
    'repo',
    abbr: 'r',
    help: 'The target GitHub repository (e.g., super-editor/super-editor).',
  );

  parser.addOption(
    'pr',
    abbr: 'p',
    help: 'The pull request number to fetch and review.',
  );

  parser.addFlag(
    'help',
    abbr: 'h',
    negatable: false,
    help: 'Displays this usage information.',
  );

  try {
    final ArgResults results = parser.parse(args);

    if (results.flag('help')) {
      _printUsage(parser);
      exit(0);
    }

    String? repoName = results['repo'] as String?;
    String? prString = results['pr'] as String?;
    final String? urlString = results['url'] as String?;

    if (urlString != null) {
      final Uri uri = Uri.parse(urlString);
      final List<String> segments = uri.pathSegments;

      if (uri.host == 'github.com' &&
          segments.length >= 4 &&
          segments[2] == 'pull') {
        repoName = '${segments[0]}/${segments[1]}';
        prString = segments[3];
      } else {
        stdout.writeln(
          'Error: The --url argument must be a valid GitHub Pull Request URL.\n',
        );
        _printUsage(parser);
        exit(1);
      }
    }

    if (repoName == null || prString == null) {
      stdout.writeln(
        'Error: You must provide either --url OR both --repo and --pr.\n',
      );
      _printUsage(parser);
      exit(1);
    }

    final int? prNumber = int.tryParse(prString);
    if (prNumber == null) {
      stdout.writeln(
        'Error: The pull request number must be a valid integer.\n',
      );
      _printUsage(parser);
      exit(1);
    }

    final LocalReviewAgent agent = LocalReviewAgent(
      repoName: repoName,
      prNumber: prNumber,
      apiKey: apiKey,
    );

    await agent.runReview();
  } on FormatException catch (e) {
    stdout.writeln('Error parsing arguments: ${e.message}\n');
    _printUsage(parser);
    exit(1);
  }
}

class LocalReviewAgent {
  static final String instructionsFilePath = p.join(
    'skills',
    'reviewing-code',
    'ai_review_prompt.md',
  );

  LocalReviewAgent({
    required this.repoName,
    required this.prNumber,
    required this.apiKey,
  });

  final String repoName;
  final int prNumber;
  final String apiKey;

  Future<void> runReview() async {
    final String prompt = await _readSystemPrompt();
    final String diff = await _fetchPullRequestDiff();

    final String reviewOutput = await _generateReview(
      prompt: prompt,
      diff: diff,
    );

    stdout.writeln('\n--- LLM Review Output ---\n');
    stdout.writeln(reviewOutput);
  }

  Future<String> _readSystemPrompt() async {
    final File promptFile = await findInstructionsFile();

    return PromptInstructions.load(promptFile);
  }

  static Future<File> findInstructionsFile({
    String? currentDirectoryPath,
    Uri? scriptUri,
  }) async {
    final Set<String> candidates = {
      p.normalize(
        p.absolute(
          instructionsFilePath,
          currentDirectoryPath ?? Directory.current.path,
        ),
      ),
    };

    scriptUri ??= Platform.script;
    if (scriptUri.scheme == 'file') {
      candidates.addAll(
        _candidatePathsFromDirectory(p.dirname(scriptUri.toFilePath())),
      );
    }

    candidates.addAll(
      _candidatePathsFromDirectory(
        currentDirectoryPath ?? Directory.current.path,
      ),
    );

    for (final String candidatePath in candidates) {
      final File candidate = File(candidatePath);
      if (await candidate.exists()) {
        return candidate;
      }
    }

    throw FileSystemException(
      'Missing instructions file',
      instructionsFilePath,
    );
  }

  static Iterable<String> _candidatePathsFromDirectory(
    String directoryPath,
  ) sync* {
    String directory = p.normalize(p.absolute(directoryPath));

    while (true) {
      yield p.join(directory, instructionsFilePath);

      final String parent = p.dirname(directory);
      if (parent == directory) {
        return;
      }

      directory = parent;
    }
  }

  Future<String> _fetchPullRequestDiff() async {
    final ProcessResult result = await Process.run('gh', [
      'pr',
      'diff',
      prNumber.toString(),
      '--repo',
      repoName,
    ]);

    if (result.exitCode != 0) {
      throw ProcessException(
        'gh',
        [],
        'Failed to download PR diff: ${result.stderr}',
      );
    }

    return result.stdout as String;
  }

  Future<String> _generateReview({
    required String prompt,
    required String diff,
  }) async {
    stdout.writeln('Sending diff to Gemini for review...');

    final GenerativeModel model = GenerativeModel(
      model: 'gemini-2.5-flash', // Updated to the current Flash model
      apiKey: apiKey,
      systemInstruction: Content.system(prompt),
    );

    try {
      final GenerateContentResponse response = await model.generateContent([
        Content.text(
          'Please review the following PR diff against our project standards:\n\n$diff',
        ),
      ]);

      if (response.text != null) {
        return response.text!;
      } else {
        throw Exception('Gemini returned an empty response.');
      }
    } catch (e) {
      throw Exception('Failed to generate review from Gemini: $e');
    }
  }
}

class PromptInstructions {
  static const int maxImportDepth = 4;
  static final RegExp _importPattern = RegExp(r'(^|\s)@([^\s]+)');

  static Future<String> load(File entrypoint) {
    return _loadFile(
      p.normalize(p.absolute(entrypoint.path)),
      importStack: const [],
      depth: 0,
    );
  }

  static Future<String> _loadFile(
    String filePath, {
    required List<String> importStack,
    required int depth,
  }) async {
    if (depth > maxImportDepth) {
      throw FileSystemException(
        'Instruction imports exceed the maximum depth of $maxImportDepth',
        filePath,
      );
    }

    final String normalizedPath = p.normalize(p.absolute(filePath));
    if (importStack.contains(normalizedPath)) {
      throw FileSystemException(
        'Circular instruction import: ${[...importStack, normalizedPath].join(' -> ')}',
        normalizedPath,
      );
    }

    final File file = File(normalizedPath);
    if (!await file.exists()) {
      throw FileSystemException('Missing instruction import', normalizedPath);
    }

    final String contents = await file.readAsString();
    final StringBuffer expanded = StringBuffer();
    var lastMatchEnd = 0;

    for (final RegExpMatch match in _importPattern.allMatches(contents)) {
      expanded.write(contents.substring(lastMatchEnd, match.start));
      expanded.write(match.group(1));

      final String importPath = match.group(2)!;
      final String resolvedImportPath = _resolveImportPath(
        importPath,
        fromDirectory: p.dirname(normalizedPath),
      );
      expanded.write(
        await _loadFile(
          resolvedImportPath,
          importStack: [...importStack, normalizedPath],
          depth: depth + 1,
        ),
      );

      lastMatchEnd = match.end;
    }

    expanded.write(contents.substring(lastMatchEnd));
    return expanded.toString();
  }

  static String _resolveImportPath(
    String importPath, {
    required String fromDirectory,
  }) {
    if (p.isAbsolute(importPath)) {
      return p.normalize(importPath);
    }

    if (importPath.startsWith('~/')) {
      final String? homeDirectory = Platform.environment['HOME'];
      if (homeDirectory == null || homeDirectory.isEmpty) {
        throw FileSystemException(
          'Cannot resolve home-relative instruction import without HOME',
          importPath,
        );
      }

      return p.normalize(p.join(homeDirectory, importPath.substring(2)));
    }

    return p.normalize(p.join(fromDirectory, importPath));
  }
}

void _printUsage(ArgParser parser) {
  stdout.writeln(
    'Executes a local LLM review against an open GitHub Pull Request.',
  );
  stdout.writeln('\nUsage:');
  stdout.writeln('  dart review_agent.dart --url <github_pr_url>');
  stdout.writeln(
    '  dart review_agent.dart --repo <repo_name> --pr <pr_number>',
  );
  stdout.writeln('\nOptions:');
  stdout.writeln(parser.usage);
}
