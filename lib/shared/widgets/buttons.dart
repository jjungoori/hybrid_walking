import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

class MyTextButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final Color color;

  const MyTextButton({
    super.key,
    required this.onPressed,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return MyButton(
      onPressed: onPressed,
      color: color,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }
}

class MyButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  final Color color;

  const MyButton({
    super.key,
    required this.onPressed,
    required this.child,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: DefaultDatas.borderRadius,
      splashColor: ColorDatas.splashColor,
      child: Ink(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: DefaultDatas.borderRadius,
        ),
        child: child,
      ),
    );
  }
}

class MyRootButton extends StatelessWidget {
  final String route;

  const MyRootButton({
    super.key,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return MyButton(
      onPressed: () => context.go(route),
      color: ColorDatas.button,
      child: Center(
        child: Text(
          route,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }
}

class MySquareButton extends StatelessWidget {
  final Color color;
  final String title;
  final String description;

  const MySquareButton({
    super.key,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: MyButton(
        onPressed: () {},
        color: color,
        child: Padding(
          padding: DefaultDatas.buttonPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextDatas.title.copyWith(color: ColorDatas.onPrimaryTitle),
              ),
              Text(
                description,
                style: TextDatas.description.copyWith(color: ColorDatas.onPrimaryDescription),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyAnimatedButton extends StatefulWidget {
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final Widget child;
  final Color color;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;

  const MyAnimatedButton({
    super.key,
    required this.onPressed,
    required this.child,
    required this.color,
    this.gradient,
    this.shadows,
    this.onLongPress,
  });

  @override
  State<MyAnimatedButton> createState() => _MyAnimatedButtonState();
}

class _MyAnimatedButtonState extends State<MyAnimatedButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleDownAnimation;
  late final Animation<double> _scaleUpAnimation;
  bool reverse = false;

  @override
  void initState() {
    super.initState();

    const targetSize = 0.9;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleDownAnimation = Tween<double>(begin: 1.0, end: targetSize).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCirc),
    );

    _scaleUpAnimation = Tween<double>(begin: targetSize, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCirc),
    );
  }

  void _onTapDown(TapDownDetails details) {
    if (!mounted) return;
    reverse = false;
    _controller.forward(from: 0.0);
  }

  void _onTapCancel() {
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 30), () {
      if (!mounted) return;
      reverse = true;
      _controller.forward(from: 0.0);
    });
  }

  void _onTapUp() {
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 30), () {
      if (!mounted) return;
      reverse = true;
      _controller.forward(from: 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: !reverse ? _scaleDownAnimation.value : _scaleUpAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              boxShadow: widget.shadows,
              borderRadius: DefaultDatas.borderRadius,
            ),
            child: ClipRRect(
              borderRadius: DefaultDatas.borderRadius,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onPressed,
                  onTapDown: _onTapDown,
                  onLongPress: widget.onLongPress,
                  onTapUp: (details) => _onTapUp(),
                  onTapCancel: _onTapCancel,
                  borderRadius: DefaultDatas.borderRadius,
                  splashColor: ColorDatas.splashColor,
                  child: Ink(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.color,
                      gradient: widget.gradient,
                      borderRadius: DefaultDatas.borderRadius,
                    ),
                    child: widget.child,
                  ),
                ),
              ),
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

class MyAnimatedSquareButton extends StatelessWidget {
  final Color color;
  final Widget title;
  final Widget description;
  final List<BoxShadow>? shadows;
  final VoidCallback onPressed;

  const MyAnimatedSquareButton({
    super.key,
    required this.title,
    required this.description,
    required this.color,
    required this.onPressed,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: MyAnimatedButton(
        onPressed: onPressed,
        color: color,
        shadows: shadows,
        child: Padding(
          padding: DefaultDatas.buttonPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              description,
            ],
          ),
        ),
      ),
    );
  }
}
