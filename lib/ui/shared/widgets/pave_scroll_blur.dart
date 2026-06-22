import 'package:flutter/material.dart';

import 'package:pave/common/effects/progressive_blur_scroll.dart';

/// Wraps a scrolling child and drives [ProgressiveBlurScroll] from a
/// [ScrollController], so content blurs out as it scrolls under a fixed top
/// area (iOS-style). Pass the SAME controller to the inner scroll view.
///
/// Set [reverse] true for reverse-anchored lists (e.g. a chat where offset 0 is
/// the newest message at the BOTTOM). For those, "scrolled under the header" is
/// driven by distance from the START of the content (`maxScrollExtent - offset`)
/// rather than the raw offset — so the blur is full at the most-recent message,
/// and only fades out as you scroll back to the very beginning.
class PaveScrollBlur extends StatefulWidget {
  const PaveScrollBlur({
    super.key,
    required this.controller,
    required this.topBarBottom,
    required this.child,
    this.maxSigma = 16,
    this.reverse = false,
  });

  final ScrollController controller;
  final double topBarBottom;
  final Widget child;
  final double maxSigma;
  final bool reverse;

  @override
  State<PaveScrollBlur> createState() => _PaveScrollBlurState();
}

class _PaveScrollBlurState extends State<PaveScrollBlur> {
  double _offset = 0;
  double _maxExtent = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_sync);
    // Sync once after first layout so a list that opens already-overflowing
    // (a long reverse chat resting at the bottom) blurs without needing a
    // scroll gesture first.
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    super.dispose();
  }

  void _sync() {
    // Read via `positions` and bail unless EXACTLY one is attached. During an
    // offAllNamed route swap the old + new screens momentarily share this
    // controller (two positions), and `controller.offset`/`.position` assert
    // `_positions.length == 1` — which would otherwise crash here.
    final positions = widget.controller.positions;
    if (positions.length != 1) return;
    final pos = positions.first;
    final o = pos.pixels;
    final m = pos.maxScrollExtent;
    if ((o - _offset).abs() > 0.5 || (m - _maxExtent).abs() > 0.5) {
      setState(() {
        _offset = o;
        _maxExtent = m;
      });
    }
  }

  /// The offset that drives the blur. For a reverse list this is the distance
  /// from the start (so the bottom / newest end reads as "fully scrolled").
  double get _blurOffset =>
      widget.reverse ? (_maxExtent - _offset).clamp(0.0, double.infinity) : _offset;

  @override
  Widget build(BuildContext context) {
    return ProgressiveBlurScroll(
      scrollOffset: _blurOffset,
      topBarBottom: widget.topBarBottom,
      maxSigma: widget.maxSigma,
      child: widget.child,
    );
  }
}
