import 'package:flutter/material.dart';

class BottomFadeGradient extends StatelessWidget {
  const BottomFadeGradient({super.key, this.height});

  static const double _defaultHeight = 60.0;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return IgnorePointer(
      child: Container(
        height: height ?? _defaultHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [surface.withValues(alpha: 0), surface],
          ),
        ),
      ),
    );
  }
}

/// Bottom fade gradient that auto-shows when the wrapped child becomes
/// scrollable.
///
/// Set [alwaysShow] to `true` to skip detection (e.g., for modal sheets
/// where content is always long).
class ScrollableBottomFade extends StatefulWidget {
  const ScrollableBottomFade({
    super.key,
    required this.child,
    this.alwaysShow = false,
  });

  final Widget child;
  final bool alwaysShow;

  @override
  State<ScrollableBottomFade> createState() => _ScrollableBottomFadeState();
}

class _ScrollableBottomFadeState extends State<ScrollableBottomFade> {
  bool _isScrollable = false;

  @override
  Widget build(BuildContext context) {
    final show = widget.alwaysShow || _isScrollable;
    return Stack(
      children: [
        if (widget.alwaysShow)
          widget.child
        else
          NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) {
              final isScrollable = notification.metrics.maxScrollExtent > 0;
              if (_isScrollable != isScrollable) {
                setState(() => _isScrollable = isScrollable);
              }
              return false;
            },
            child: widget.child,
          ),
        if (show)
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomFadeGradient(),
          ),
      ],
    );
  }
}
