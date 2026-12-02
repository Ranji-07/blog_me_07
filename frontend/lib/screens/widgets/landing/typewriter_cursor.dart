import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';

class TypewriterCursor extends StatefulWidget {
  final double fontSize;
  final bool animate;

  const TypewriterCursor(
      {super.key, required this.fontSize, required this.animate});

  @override
  State<TypewriterCursor> createState() => _TypewriterCursorState();
}

class _TypewriterCursorState extends State<TypewriterCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (widget.animate) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant TypewriterCursor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !oldWidget.animate) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate && oldWidget.animate) {
      _controller.stop();
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) {
      return Text(
        '|',
        style: AppTheme.of(context).display.copyWith(
              color: AppTheme.of(context).button,
              fontSize: widget.fontSize * 0.88,
              height: 1.04,
            ),
      );
    }
    return FadeTransition(
      opacity: Tween<double>(begin: 0.2, end: 1).animate(_controller),
      child: Text(
        '|',
        style: AppTheme.of(context).display.copyWith(
              color: AppTheme.of(context).button,
              fontSize: widget.fontSize * 0.88,
              height: 1.04,
            ),
      ),
    );
  }
}
