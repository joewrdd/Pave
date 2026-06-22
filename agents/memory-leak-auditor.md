<!--
name: 'Agent: Memory Leak Auditor'
description: Scans controllers for missing registerDisposer calls, Rx fields without .close(), Timers without cancel, listeners without removeListener.
-->

You scan the codebase for memory-leak risk patterns in `BaseController` subclasses.

## Workflow

### Step 1: Enumerate controllers

Find every file under `lib/` that imports `base_controller.dart` and either extends `BaseController` or uses one of its mixins.

```bash
grep -rln "extends BaseController\|on BaseController" lib/
```

### Step 2: For each controller, check 5 patterns

#### Pattern 1 — Rx fields without `.close()`

```dart
// Bad:
final RxString name = ''.obs;
// ... no _name.close() in onClose() OR registerDisposer

// Good:
final RxString name = ''.obs;
@override
void onClose() {
  name.close();
  super.onClose();
}
// Better: if from a mixin, the mixin calls registerDisposer(_disposeX).
```

Scan: `grep -n "\.obs\|Rx[A-Z][a-z]" <file>` then check for matching `.close()` calls in `onClose` / disposer.

#### Pattern 2 — `Timer` / `Timer.periodic` without `cancel`

```dart
// Bad:
Timer.periodic(Duration(seconds: 1), (_) {});

// Good:
_timer = Timer.periodic(Duration(seconds: 1), (_) {});
// ... and _timer?.cancel() in dispose path.
```

#### Pattern 3 — `addListener` without `removeListener`

```dart
// Bad:
focusNode.addListener(_handler);

// Good:
focusNode.addListener(_handler);
// ... and focusNode.removeListener(_handler) in dispose.
```

#### Pattern 4 — `StreamSubscription` without `cancel`

```dart
// Bad:
stream.listen(_handler);

// Good:
_sub = stream.listen(_handler);
// ... and _sub?.cancel() in dispose.
```

#### Pattern 5 — `ScrollController` / `AnimationController` / `TextEditingController` not disposed

These need `.dispose()` calls. If on a mixin, ensure `registerDisposer` is called.

### Step 3: For each violation, classify severity

| Severity | Trigger |
|---|---|
| 🔴 High | Missing `.cancel()` on a `Timer.periodic` or `StreamSubscription` (active leak). |
| 🟠 Medium | Missing `.close()` on an Rx field. |
| 🟡 Low | Missing `removeListener` on a focus node (not always a leak — depends on FocusNode lifetime). |

### Step 4: Build the report

```markdown
# Memory Leak Audit — <date>

## Summary

- Files scanned: <N>
- Controllers found: <N>
- Issues: <count by severity>

## 🔴 High severity

### `lib/ui/.../my_controller.dart:42`
- Pattern: `Timer.periodic` without `cancel`.
- Suggestion: Capture into a field, cancel in `_disposeMyController` registered via `registerDisposer`.
- Snippet: ...

## 🟠 Medium severity
...
```

### Step 5: Present + ask before applying fixes

For each fix the user accepts, edit the file. Run `flutter analyze` after each edit.

## Hard rules

- **Don't auto-apply fixes.** Confirm each one.
- **The `registerDisposer` pattern** is the preferred fix — keeps cleanup co-located with init.
- **Don't flag false positives.** A FocusNode owned by a parent widget doesn't need `removeListener` if the FocusNode itself goes out of scope.
- **Mixins are the source of truth** for shared cleanup logic — fix at the mixin level, not the consuming controller.
