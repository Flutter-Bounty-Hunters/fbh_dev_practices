import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../bin/review_agent.dart';

void main() {
  final String appDirectory = p.normalize(p.absolute('.'));
  final String repoRoot = p.normalize(p.absolute('..', '..'));
  final String expectedSkillPath = p.join(
    repoRoot,
    'skills',
    'reviewing-code',
    'ai_review_prompt.md',
  );

  test('finds review skill when run from the repo root', () async {
    final File skillFile = await LocalReviewAgent.findInstructionsFile(
      currentDirectoryPath: repoRoot,
      scriptUri: Uri.file(p.join(appDirectory, 'bin', 'review_agent.dart')),
    );

    expect(skillFile.path, expectedSkillPath);
  });

  test('finds review skill when run from the app directory', () async {
    final File skillFile = await LocalReviewAgent.findInstructionsFile(
      currentDirectoryPath: appDirectory,
      scriptUri: Uri.file(p.join(appDirectory, 'bin', 'review_agent.dart')),
    );

    expect(skillFile.path, expectedSkillPath);
  });

  test(
    'finds review skill when invoked from a standalone executable path',
    () async {
      final File skillFile = await LocalReviewAgent.findInstructionsFile(
        currentDirectoryPath: appDirectory,
        scriptUri: Uri.file(p.join(appDirectory, 'build', 'review_agent')),
      );

      expect(skillFile.path, expectedSkillPath);
    },
  );

  test('expands imports in the review instructions', () async {
    final File skillFile = await LocalReviewAgent.findInstructionsFile(
      currentDirectoryPath: repoRoot,
      scriptUri: Uri.file(p.join(appDirectory, 'bin', 'review_agent.dart')),
    );

    final String prompt = await PromptInstructions.load(skillFile);

    expect(
      prompt,
      contains('You are a strict, concise automated PR reviewer.'),
    );
    expect(prompt, contains('### Code Formatting'));
    expect(prompt, contains('#### Always use braces for code blocks'));
    expect(prompt, contains('### Testing'));
    expect(prompt, contains('#### Test Groups and Names'));
    expect(prompt, isNot(contains('@code_formatting.md')));
    expect(prompt, isNot(contains('@tests.md')));
  });

  test('resolves nested imports relative to the containing file', () async {
    final Directory tempDirectory = await Directory.systemTemp.createTemp(
      'review_agent_prompt_test_',
    );
    addTearDown(() => tempDirectory.delete(recursive: true));

    final Directory nestedDirectory = Directory(
      p.join(tempDirectory.path, 'nested'),
    )..createSync();
    final File entrypoint = File(p.join(tempDirectory.path, 'entry.md'))
      ..writeAsStringSync('Root\n@nested/child.md');
    File(
      p.join(nestedDirectory.path, 'child.md'),
    ).writeAsStringSync('Child\n@leaf.md');
    File(p.join(nestedDirectory.path, 'leaf.md')).writeAsStringSync('Leaf');

    final String prompt = await PromptInstructions.load(entrypoint);

    expect(prompt, contains('Root'));
    expect(prompt, contains('Child'));
    expect(prompt, contains('Leaf'));
  });

  test('fails when an imported instruction file is missing', () async {
    final Directory tempDirectory = await Directory.systemTemp.createTemp(
      'review_agent_prompt_test_',
    );
    addTearDown(() => tempDirectory.delete(recursive: true));

    final File entrypoint = File(p.join(tempDirectory.path, 'entry.md'))
      ..writeAsStringSync('@missing.md');

    expect(
      PromptInstructions.load(entrypoint),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('fails when instruction imports are circular', () async {
    final Directory tempDirectory = await Directory.systemTemp.createTemp(
      'review_agent_prompt_test_',
    );
    addTearDown(() => tempDirectory.delete(recursive: true));

    final File first = File(p.join(tempDirectory.path, 'first.md'))
      ..writeAsStringSync('@second.md');
    File(
      p.join(tempDirectory.path, 'second.md'),
    ).writeAsStringSync('@first.md');

    expect(PromptInstructions.load(first), throwsA(isA<FileSystemException>()));
  });
}
