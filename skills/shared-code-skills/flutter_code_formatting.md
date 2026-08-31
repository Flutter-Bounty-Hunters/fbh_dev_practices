## Flutter Code Formatting

### Decomposing `build()` Methods

#### Prefer Decomposed Build Methods Over Intermediate Widgets
When possible, avoid creating intermediate widget references in a `build()` method. Instead, try to compose
a single widget tree in the `return` statement.

Bad:
```dart
Widget build(BuildContext context) {
  var child = Avatar();

  child = Center(
    child: child,
  )

  return ListTile(
    leading: child,
  );
}
```

Good:
```dart
Widget build(BuildContext context) {
  return ListTile(
    leading: Center(
      child: Avatar(),
    ),
  );
}
```

#### Naming Decomposed Build Methods
A method that returns a widget should be prefixed with `build`.

Bad:
```dart
Widget build(BuildContext context) {
  return Column(
    children: [
      _listTile(context),
      _listTile(context),
    ],
  );
}

Widget _listTile(BuildContext context) {
  return ListTile();
}
```

Good:
```dart
Widget build(BuildContext context) {
  return Column(
    children: [
      _buildListTile(context),
      _buildListTile(context),
    ],
  );
}

Widget _buildListTile(BuildContext context) {
  return ListTile();
}
```

### Scheduling Frames
When possible, avoid scheduling work at the end of frames with `addPostFrameCallback()`. This should be a last resort,
when there's no reasonable or canonical way to achieve the goal, other than to do work at the end of the current frame.

When using `addPostFrameCallback()`, always add a short, concise comment about why it's needed.

Bad:
```dart
WidgetBinding.instance.addPostFrameCallback((_) {
  if (!mounted) {
    return;
  }

  _scrollToNewest();
  _landingOnNewest = false;
});
```

Good:
```dart
// Auto-scroll to bottom at end of frame. Must happen at end of frame
// because we don't know viewport height until layout is complete.
WidgetBinding.instance.addPostFrameCallback((_) {
  if (!mounted) {
    return;
  }

  _scrollToNewest();
  _landingOnNewest = false;
});
```