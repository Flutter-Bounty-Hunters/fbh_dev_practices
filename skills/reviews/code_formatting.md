# Dart & Flutter Code Formatting Guidelines

## Code Formatting
### Always use braces for code blocks
Always use braces for code blocks, e.g., conditionals, loops.

Good:

    if (someCondition) {
      myBehavior();
    }

Bad:

    if (someCondition) myBehavior();

Good:

    for (int i = 0; i < something; i += 1) {
      myBehavior(i);
    }

Bad:

    for (int i = 0; i < something; i += 1) myBehavior(i);

### Prefer Guard Clauses
Prefer guard clauses over nested if-statements, when returning early.

Good:

    if (!condition1) {
      return;
    }

    if (!condition2) {
      return;
    }

    doSomething();

Bad:

    if (condition1) {
      if (condition 2) {
        doSomething();
      }
    }

## Code Ordering
When writing, refactoring, or outputting Dart and Flutter code, you must strictly adhere to the following rules:

### File-Level Organization
* Order all file contents from high-level architecture/concepts down to low-level implementation details.
* Following the high-to-low hierarchy, order components from public to private.

### Class Member Ordering
Strictly order all class members in the following exact sequence:
1. Static properties
2. Static methods
3. Factory constructors
4. Named constructors
5. Default constructors
6. Instance Properties
7. Instance Methods
8. `toString()` implementation (if applicable)
9. `hashCode` and `==` methods (if applicable)

*Sorting within groups:* Within each of the 9 groups above, sort the items from high-level to low-level, and then from public to private. In general, a private
method should appear somewhere after the code that calls it.

### Naming Conventions
* **Forbidden Terms:** Never use generic terms like "helper", "utility", "manager",
"data", or "model". Always find meaningful, domain-specific names that describe the actual behavior or data, or omit the descriptor entirely.

## Code Comments
### Comment Dividers
Don't use comments to mark sections of source code.

Bad:

    // -------------------------------------------------
    // Configuration.
    // -------------------------------------------------
