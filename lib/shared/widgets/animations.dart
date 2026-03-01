import 'package:flutter/material.dart';

class MyMaskRisingWidget extends StatefulWidget {
  final Widget child;
  final int startTime;
  final double height;

  const MyMaskRisingWidget({
    super.key,
    required this.child,
    required this.startTime,
    required this.height,
  });

  @override
  State<MyMaskRisingWidget> createState() => _MyMaskRisingWidgetState();
}

class _MyMaskRisingWidgetState extends State<MyMaskRisingWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _positionAnimation;
  late final double _height;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _height = widget.height;

    _positionAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: const Offset(0, 0),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCirc),
    );

    Future.delayed(Duration(seconds: widget.startTime), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ClipRect(
          child: SizedBox(
            height: _height,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  bottom: -_height * _positionAnimation.value.dy,
                  child: widget.child,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class MyOpacityRisingWidget extends StatefulWidget {
  final int startTime;
  final VoidCallback? onEnd;
  final Widget child;

  const MyOpacityRisingWidget({
    super.key,
    required this.child,
    required this.startTime,
    this.onEnd,
  });

  @override
  State<MyOpacityRisingWidget> createState() => _MyOpacityRisingWidgetState();
}

class _MyOpacityRisingWidgetState extends State<MyOpacityRisingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _positionAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCirc),
    );
    _positionAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: const Offset(0, 0),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCirc),
    );

    Future.delayed(Duration(milliseconds: widget.startTime), () {
      if (!mounted) return;
      _controller.forward().then((value) {
        if (!mounted) return;
        widget.onEnd?.call();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.translate(
            offset: _positionAnimation.value * 50,
            child: widget.child,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class ShakingWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double shakeOffset;

  const ShakingWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 200),
    this.shakeOffset = 0.1,
  });

  @override
  State<ShakingWidget> createState() => _ShakingWidgetState();
}

class _ShakingWidgetState extends State<ShakingWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -widget.shakeOffset, end: widget.shakeOffset)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value,
          child: widget.child,
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
