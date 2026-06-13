### Testing
Every PR that modifies or adds production source code (e.g., `lib/**/*.dart`) must also include corresponding test modifications or new test files (e.g., `test/**/*_test.dart`) within the same diff. If production code changes but no test files appear in the diff, flag it as a violation.

#### Test Groups and Names
Every test group name should end with " >". Each ">" separates a category of behavior.

Good:

    group("Super Editor > hover cursors >", () {...});

Bad:

    group("Super Editor hover cursors", () {...});

