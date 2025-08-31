import 'package:flutter/material.dart';

class FadeInImageWidget extends StatefulWidget {
  const FadeInImageWidget({
    super.key,
    required this.imagePath,
    this.duration = const Duration(seconds: 2),
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  final String imagePath;
  final Duration duration;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  State<FadeInImageWidget> createState() => _FadeInImageWidgetState();
}

class _FadeInImageWidgetState extends State<FadeInImageWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward(); // start fade animation once
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Image.asset(
        widget.imagePath,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
      ),
    );
  }
}
