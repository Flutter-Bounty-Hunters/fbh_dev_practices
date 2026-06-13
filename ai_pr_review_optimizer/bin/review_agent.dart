import 'dart:io';
import 'package:args/args.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

void main(List<String> args) async {
  final String? apiKey = Platform.environment['GEMINI_PR_REVIEW_KEY'];

  if (apiKey == null) {
    stdout.writeln('Error: GEMINI_PR_REVIEW_KEY environment variable is not set.');
    stdout.writeln('Please run: export GEMINI_PR_REVIEW_KEY="your_api_key_here"\n');
    exit(1);
  }

  final ArgParser parser = ArgParser();

  parser.addOption(
    'url',
    abbr: 'u',
    help: 'The full GitHub Pull Request URL (e.g., https://github.com/super-editor/super-editor/pull/1234).',
  );

  parser.addOption('repo', abbr: 'r', help: 'The target GitHub repository (e.g., super-editor/super-editor).');

  parser.addOption('pr', abbr: 'p', help: 'The pull request number to fetch and review.');

  parser.addFlag('help', abbr: 'h', negatable: false, help: 'Displays this usage information.');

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

      if (uri.host == 'github.com' && segments.length >= 4 && segments[2] == 'pull') {
        repoName = '${segments[0]}/${segments[1]}';
        prString = segments[3];
      } else {
        stdout.writeln('Error: The --url argument must be a valid GitHub Pull Request URL.\n');
        _printUsage(parser);
        exit(1);
      }
    }

    if (repoName == null || prString == null) {
      stdout.writeln('Error: You must provide either --url OR both --repo and --pr.\n');
      _printUsage(parser);
      exit(1);
    }

    final int? prNumber = int.tryParse(prString);
    if (prNumber == null) {
      stdout.writeln('Error: The pull request number must be a valid integer.\n');
      _printUsage(parser);
      exit(1);
    }

    final LocalReviewAgent agent = LocalReviewAgent(repoName: repoName, prNumber: prNumber, apiKey: apiKey);

    await agent.runReview();
  } on FormatException catch (e) {
    stdout.writeln('Error parsing arguments: ${e.message}\n');
    _printUsage(parser);
    exit(1);
  }
}

class LocalReviewAgent {
  static const String instructionsFilePath = 'skills/ai_review_prompt.md';

  LocalReviewAgent({required this.repoName, required this.prNumber, required this.apiKey});

  final String repoName;
  final int prNumber;
  final String apiKey;

  Future<void> runReview() async {
    final String prompt = await _readSystemPrompt();
    final String diff = await _fetchPullRequestDiff();

    final String reviewOutput = await _generateReview(prompt: prompt, diff: diff);

    stdout.writeln('\n--- LLM Review Output ---\n');
    stdout.writeln(reviewOutput);
  }

  Future<String> _readSystemPrompt() async {
    final File promptFile = File(instructionsFilePath);

    if (!await promptFile.exists()) {
      throw FileSystemException('Missing instructions file', instructionsFilePath);
    }

    return promptFile.readAsString();
  }

  Future<String> _fetchPullRequestDiff() async {
    final ProcessResult result = await Process.run('gh', ['pr', 'diff', prNumber.toString(), '--repo', repoName]);

    if (result.exitCode != 0) {
      throw ProcessException('gh', [], 'Failed to download PR diff: ${result.stderr}');
    }

    return result.stdout as String;
  }

  Future<String> _generateReview({required String prompt, required String diff}) async {
    stdout.writeln('Sending diff to Gemini for review...');

    final GenerativeModel model = GenerativeModel(
      model: 'gemini-2.5-flash', // Updated to the current Flash model
      apiKey: apiKey,
      systemInstruction: Content.system(prompt),
    );

    try {
      final GenerateContentResponse response = await model.generateContent([
        Content.text('Please review the following PR diff against our project standards:\n\n$diff'),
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

void _printUsage(ArgParser parser) {
  stdout.writeln('Executes a local LLM review against an open GitHub Pull Request.');
  stdout.writeln('\nUsage:');
  stdout.writeln('  dart review_agent.dart --url <github_pr_url>');
  stdout.writeln('  dart review_agent.dart --repo <repo_name> --pr <pr_number>');
  stdout.writeln('\nOptions:');
  stdout.writeln(parser.usage);
}
