### Code Formatting

#### Always use braces for code blocks
Always use braces for code blocks, e.g., conditionals, loops.

Good:

    if (someCondition) {
      myBehavior();
    }

Bad:

    if (someCondition) myBehavior();

#### Avoid abbreviations
Avoid using abbreviations, unless a name would otherwise be very long.

Good: "context"
Bad: "ctx"

Good: "document"
Bad: "doc"

Good: "json"
Bad: "jsn"

Good: "topLeft"
Bad: "tl"

Good: "size"
Bad: "sz"

Good: "golden"
Bad: "g"

#### No Nested Methods
**Don't** define methods within other methods.

Bad:
```dart
void method1() {
  void method2() {
    // ...
  }

  method2();
}
```

#### High level members first
In a file, place higher level members above lower level member. But also preserve locality so
that low level members that are only relevant to a particular method, or group of methods, appears
just after them.

Good:

```dart
CleanRequest parseCleanCommandArguments(List<String> arguments) { 
  // Code that uses _defaultCleanTargetPath, _argVerbose, and _argVerboseShort
}

const _defaultCleanTargetPath = "test_goldens";
const _argVerbose = "--verbose";
const _argVerboseShort = "-v";

Future<CleanResult> cleanGoldenFailures(
  CleanRequest request, {
  void Function(String line)? printLine,
}) async { /* implementation */ }
```

Bad:

```dart
const _defaultCleanTargetPath = "test_goldens";
const _argVerbose = "--verbose";
const _argVerboseShort = "-v";

CleanRequest parseCleanCommandArguments(List<String> arguments) { /* implementation */ }

Future<CleanResult> cleanGoldenFailures(
  CleanRequest request, {
  void Function(String line)? printLine,
}) async { /* implementation */ }
```

Bad:

```dart
class ExtractedGolden {
  ExtractedGolden(this.index, this.id, this.image);
  final int index;
  final String id;
  final Image image;
}

List<ExtractedGolden> extractGoldensFromSceneBytes(Uint8List bytes) {}
```

#### Constructors Before Properties
Define constructors before class properties.

Good:

```dart
class MyClass {
  const MyClass();
  
  final String property1;
  final int property2;
}
```

Bad:

```dart
class MyClass {
  final String property1;
  final int property2;
  
  const MyClass();
}
```
