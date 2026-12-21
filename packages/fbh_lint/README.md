# Flutter Bounty Hunter Lints (fbh_lint)
Lint rules for Flutter Bounty Hunter Flutter projects.

## Usage

In `pubspec.yaml`:

```yaml
dev_dependencies:
  fbh_lint: ^0.1.0
```

In `analysis_options.yaml`:

```yaml
include: package:fbh_lint/fbh_analysis_options.yaml
```

This inherits the full set of Dart SDK lints, the `leancode_lint` ruleset, and
the custom `fbh_lint` analyzer plugin rules.

## Custom Rules
`fbh_lint` ships with some custom lint rule implementations, which run as an analyzer plugin.

### `sort_statics_and_constructors_first`

Orders the members of classes, enums, mixins, extensions, and extension types:

1. Static fields, getters, and setters
2. Static methods
3. Constructors
4. Everything else (instance fields, getters, setters, and methods)

This replaces the standard `sort_constructors_first` rule, which requires
constructors to come before static members.

```dart
class Good {
  static const defaultSize = 10;

  static Good fromJson(Map<String, Object?> json) => Good(json["size"] as int);

  Good(this.size);

  final int size;
}
```

To suppress the rule for a declaration:

```dart
// ignore: fbh_lint/sort_statics_and_constructors_first
```

### `prefer_guard_clauses`

Reports an `if` without an `else` that wraps the rest of a body, when that body
forks, and inverting the `if` into an early exit would move it out one level.

A body forks when, somewhere inside it, execution leaves early (a `return`, a
`throw` statement, or a `break` or `continue` that leaves the `if`) or splits
into alternatives (an `if` with an `else`, or a `switch`). An `if` whose body
doesn't fork only adds an optional step to a single execution path, so it's
never reported. That covers the change checks in a typical `didUpdateWidget`,
and chains of nested `if`s around a single step:

```dart
// Not reported: optional steps in one execution path.
@override
void didUpdateWidget(MyWidget oldWidget) {
  super.didUpdateWidget(oldWidget);

  if (widget.controller != oldWidget.controller) {
    oldWidget.controller.removeListener(_onChange);
    widget.controller.addListener(_onChange);
  }
}
```

The rule covers two situations.

When nothing runs after the `if`, on any execution path, before the function
returns or the loop starts its next iteration, the guard is `return;` or
`continue;`. This only applies where a bare `return;` is allowed (`void` and
`Future<void>` functions, setters, constructors, and generators), and in loop
bodies:

```dart
// Reported.
void save() {
  if (isDirty) {
    if (isNew) {
      insert();
    } else {
      update();
    }
    notify();
  }
}

// Preferred.
void save() {
  if (!isDirty) {
    return;
  }

  if (isNew) {
    insert();
  } else {
    update();
  }
  notify();
}
```

When the `if` body ends with a `return` or `throw`, and the `if` is followed
only by another `return` or `throw`, that trailing statement is the guard. This
applies to functions with any return type:

```dart
// Reported.
bool tryMove() {
  if (canMove) {
    move();
    notify();
    return true;
  }
  return false;
}

// Preferred.
bool tryMove() {
  if (!canMove) {
    return false;
  }

  move();
  notify();
  return true;
}
```

It isn't reported:

- when the body doesn't fork
- inside a `switch` case, where an early exit from one case is easy to miss
  when its sibling cases don't exit (a `continue;` guard in a loop inside a
  case is still reported)
- in a `finally` block
- when the `if` has an `else`, is an `else if`, or binds variables with `case`
- when the body has fewer than 2 statements (not counting a final `return` or
  `throw`) and no nested control flow

In a chain of nested `if`s that all fork, each one is reported. Fixing the
outermost one moves the next into position.

To suppress the rule for an `if`:

```dart
// ignore: fbh_lint/prefer_guard_clauses
```
