import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_durations.dart';

enum SlideDirection { up, down, left, right }

class SlideAnimation extends StatefulWidget {
  const SlideAnimation({
    super.key,
    required this.child,
    this.duration = AppDurations.normal,
    this.direction = SlideDirection.up,
    this.offset = 24,
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final Duration duration;
  final SlideDirection direction;
  final double offset;
  final Curve curve;

  @override
  State<SlideAnimation> createState() => _SlideAnimationState();
}

class _SlideAnimationState extends State<SlideAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;

  Offset _beginOffset() {
    final o = widget.offset;
    return switch (widget.direction) {
      SlideDirection.up => Offset(0, o / 200),
      SlideDirection.down => Offset(0, -o / 200),
      SlideDirection.left => Offset(o / 200, 0),
      SlideDirection.right => Offset(-o / 200, 0),
    };
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _slide = Tween<Offset>(begin: _beginOffset(), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: widget.curve),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(position: _slide, child: widget.child);
  }
}
