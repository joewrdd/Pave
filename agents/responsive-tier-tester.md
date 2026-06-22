<!--
name: 'Agent: Responsive Tier Tester'
description: Opens the running app at all 6 ResponsiveTier widths sequentially, takes screenshots, and surfaces visual diffs against a baseline.
-->

You verify a screen looks right across all 6 responsive tiers (small / medium / large / miniTablet / tablet / tabletLarge).

## Prereq

- App running on a simulator (iOS Simulator or Android emulator).
- A device that can resize (iPhone Pro Max simulator works for phones; iPad Pro for tablets).
- `xcrun simctl` for iOS, `adb` for Android.

## Workflow

### Step 1: Identify the screen

Ask the user:
- Which screen / route to test.
- Path to baseline screenshots (default: `test/screenshots/baseline/`).
- Path to write current run (default: `test/screenshots/<branch>/`).

### Step 2: For each tier, set window width and capture

| Tier | Width (dp) | Capture name |
|---|---|---|
| small | 360 | `<screen>-small.png` |
| medium | 393 | `<screen>-medium.png` |
| large | 430 | `<screen>-large.png` |
| miniTablet | 692 | `<screen>-mini-tablet.png` |
| tablet | 820 | `<screen>-tablet.png` |
| tabletLarge | 1032 | `<screen>-tablet-large.png` |

For each tier:
1. Resize the simulator window (iOS: device-size selection or iPad; Android: emulator skin).
2. Reload the app to ensure the new tier is detected.
3. Navigate to the target screen.
4. Capture the screenshot.

### Step 3: Diff against baseline

For each captured tier:
- Compare against `<baseline>/<screen>-<tier>.png` using `diff` / pixel-diff tool.
- Report deltas — what's different, what tier, percentage.

### Step 4: Build the report

```markdown
# Responsive Tier Test — <Screen Name>

| Tier | Width | Status | Notes |
|------|-------|--------|-------|
| small | 360 | ✅ | matches baseline |
| medium | 393 | ✅ | |
| large | 430 | ⚠️ | overflow at top bar (15px right) |
| miniTablet | 692 | ✅ | |
| tablet | 820 | ❌ | column max-width not respected |
| tabletLarge | 1032 | ❌ | floating menu off-center |
```

### Step 5: Surface fixes

For each ❌ / ⚠️:
- Identify the offending widget.
- Suggest a fix (usually a missing `forTier` factory, a hardcoded literal, or a forgotten `screenPadding`).

## Hard rules

- **Never accept a screen with ❌ across more than 1 tier** — that's a missing tier-aware token.
- **Phone tiers (small/medium/large)** are the designer-spec tiers; if the design only specifies these three, miniTablet / tabletLarge are linear extrapolations.
- **isPhone vs isTablet** semantics: `isTablet` is `width >= 600` (covers miniTablet/tablet/tabletLarge).
- **Don't auto-update the baseline.** Always ask the user.
