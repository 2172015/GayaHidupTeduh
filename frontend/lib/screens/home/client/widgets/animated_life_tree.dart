// widgets/animated_life_tree.dart
import 'package:flutter/material.dart';

class AnimatedLifeTree extends StatefulWidget {
  final String assetPath;
  final double height;
  final bool pulse; // true jika belum check-in
  final Color? color;
  final BlendMode? blendMode;

  const AnimatedLifeTree({
    super.key,
    required this.assetPath,
    required this.height,
    this.pulse = false,
    this.color,
    this.blendMode,
  });

  @override
  State<AnimatedLifeTree> createState() => _AnimatedLifeTreeState();
}

class _AnimatedLifeTreeState extends State<AnimatedLifeTree>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hormati pengaturan aksesibilitas "kurangi animasi"
    if (MediaQuery.disableAnimationsOf(context)) {
      return _tree();
    }

    return AnimatedBuilder(
      animation: _curve,
      child: _tree(),
      builder: (context, child) {
        final t = _curve.value; // 0..1
        return Transform.translate(
          offset: Offset(0, -6 * t), // naik-turun 6 px
          child: Transform.scale(
            scale: 1.0 + (widget.pulse ? 0.025 : 0.012) * t,
            alignment: Alignment.bottomCenter, // tumbuh dari akar
            child: child,
          ),
        );
      },
    );
  }

  Widget _tree() => Image.asset(
    widget.assetPath,
    height: widget.height,
    alignment: Alignment.bottomCenter,
    fit: BoxFit.contain,
    color: widget.color,
    colorBlendMode: widget.blendMode,
  );
}
