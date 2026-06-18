import 'package:flutter/material.dart';

class BounceScale extends StatefulWidget {
  const BounceScale({
    super.key,
    required this.child,
    this.min = 0.95, // how much it shrinks
    this.max = 1.05, // how much it grows
    this.duration = const Duration(milliseconds: 1200),
    this.curve = Curves.easeInOut,
    this.animate = true,
  });

  final Widget child;
  final double min;
  final double max;
  final Duration duration;
  final Curve curve;
  final bool animate;

  @override
  State<BounceScale> createState() => _BounceScaleState();
}

class _BounceScaleState extends State<BounceScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _anim = Tween<double>(
      begin: widget.min,
      end: widget.max,
    ).chain(CurveTween(curve: widget.curve)).animate(_ctrl);

    if (widget.animate) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant BounceScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      if (widget.animate) {
        _ctrl.repeat(reverse: true);
      } else {
        _ctrl.stop();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _anim, child: widget.child);
  }
}
