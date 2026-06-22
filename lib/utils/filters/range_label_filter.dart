/// Generic range-label matcher for filter chips like `0-300 cal` or `1200+ cal`.
///
/// Strips a unit suffix and parses ranges. Supports `<min>-<max>` and
/// `<min>+` (open-ended) formats.
class RangeLabelFilter {
  RangeLabelFilter._();

  static bool matchesAny({
    required num value,
    required Iterable<String> labels,
    required String unit,
  }) {
    for (final raw in labels) {
      final label = raw.replaceAll(unit, '').replaceAll(' ', '');

      if (label.contains('+')) {
        final threshold = int.tryParse(label.split('+').first) ?? 0;
        if (value >= threshold) return true;
      } else {
        final parts = label.split('-');
        if (parts.length != 2) continue;
        final min = int.tryParse(parts[0]);
        final max = int.tryParse(parts[1]);
        if (min == null || max == null) continue;
        if (value >= min && value <= max) return true;
      }
    }
    return false;
  }
}
