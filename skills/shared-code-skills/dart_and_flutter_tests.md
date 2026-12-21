### Testing
Every PR that modifies or adds production source code (e.g., `lib/**/*.dart`) must also include corresponding test modifications or new test files (e.g., `test/**/*_test.dart` or `test_goldens/**/*_test.dart`) within the same diff. If production code changes but no test files appear in the diff, flag it as a violation.

#### Test Groups and Names
Every test group name should end with " >". Each ">" separates a category of behavior.

Good:

    group("Super Editor > hover cursors >", () {...});

Bad:

    group("Super Editor hover cursors", () {...});

Group names and tests names, whenever possible, should reflect English words, rather than code
symbol names.

Good:

    group("Device Configurations >", () {...});

Bad:

    group("DeviceConfigurations >", () {...});

Good:

    testWidgets("tapping on caret shows popover toolbar", (tester) async {...});

Bad:

    testWidgets("IOSGestureInteractor shows IOSPopoverToolbar in _onTap", (tester) async {...});

#### Test Code Organization
Place testing tools within a test suite at the bottom of the file, make them private, and order them from
high level > low level, and first used > last used.

Good:

    void main() {
      testWidgets("some test", () {});
    }

    Future<void> _pumpScaffold(WidgetTester tester) {}

    Future<void> _simulateSwipe(WidgetTester tester) {}

    const _cardWidth = 300.0;

Bad:

    void main() {
      Future<void> pumpScaffold(WidgetTester tester) {}

      Future<void> simulateSwipe(WidgetTester tester) {}

      const cardWidth = 300.0;

      testWidgets("some test", () {});
    }

Bad:

    Future<void> _pumpScaffold(WidgetTester tester) {}

    Future<void> _simulateSwipe(WidgetTester tester) {}

    const _cardWidth = 300.0;

    void main() {
      testWidgets("some test", () {});
    }

**Don't** add Dart Docs or comments above the `main()` method, unless there is an unusual reason that
the test suite needs critical documentation about what the entire suite is doing.

Bad:

    // Documentation about the test suite that mostly adds noise.
    //
    // The most important comments tend to belong within a given test - ideally documenting
    // a specific line.
    void main() {
      testWidgets("some test", () {});
    }

#### Widget Tests
Use `flutter_test_robots` in all widget tests to simulate user behavior (such as typing, keyboard input, gestures, and other user interactions) rather than manually constructing low-level input events or invoking internal widget APIs directly.

#### Golden Tests
- **Directory:** Place all golden tests in a dedicated `test_goldens/` directory rather than inside `test/`.
- **Runner:** Run and update golden tests with `golden_runner` so that local golden painting matches the GitHub Ubuntu runner environment.
- **Galleries and timelines:** Use `flutter_test_goldens` to assemble golden galleries and timelines.