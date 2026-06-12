import 'dart:math';

import 'package:flutter/widgets.dart';

/// Types [text] out character by character. The full text is laid out
/// invisibly underneath so surrounding layout doesn't shift while typing.
class TypewriterText extends StatefulWidget {
  const TypewriterText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText>
    with SingleTickerProviderStateMixin {
  static const _msPerCharacter = 28;
  static const _maxDurationMs = 2500;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: min(_maxDurationMs, _msPerCharacter * widget.text.length),
      ),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final visibleCharacters = (_controller.value * widget.text.length)
            .round();
        return Stack(
          children: [
            Opacity(opacity: 0, child: Text(widget.text, style: widget.style)),
            Text(
              widget.text.substring(0, visibleCharacters),
              style: widget.style,
            ),
          ],
        );
      },
    );
  }
}

/// Fades its child in on first build; pairs with [TypewriterText] for the
/// secondary texts in expanded quote cards.
class EaseIn extends StatelessWidget {
  const EaseIn({
    super.key,
    this.duration = const Duration(milliseconds: 600),
    required this.child,
  });

  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: child,
    );
  }
}
