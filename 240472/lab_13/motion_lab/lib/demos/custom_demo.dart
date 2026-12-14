import 'package:flutter/material.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: Stack(
        children: [
          CustomPaint(
            painter: WavePainter(_controller, Colors.teal.withValues(alpha: 0.35)),
            child: const SizedBox.expand(),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 0.75),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => SizedBox(
                    width: 140,
                    height: 140,
                    child: CustomPaint(
                      painter: RingPainter(value),
                      child: Center(
                        child: Text(
                          '${(value * 100).round()}%',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 120,
                  height: 40,
                  child: CustomPaint(
                    painter: LoadingDotsPainter(_controller),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}