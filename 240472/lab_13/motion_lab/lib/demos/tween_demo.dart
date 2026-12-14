import 'dart:math' as math;
import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  static const _curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  void _toggle() {
    setState(() {
      _target = _target == 0 ? 1 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DropdownButton<Curve>(
            value: _curve,
            items: [
              for (final entry in _curves.entries)
                DropdownMenuItem(value: entry.value, child: Text(entry.key)),
            ],
            onChanged: (c) {
              if (c != null) setState(() => _curve = c);
            },
          ),
          const SizedBox(height: 32),
          Center(
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: Colors.grey.shade300,
                end: _target == 1 ? Colors.teal.shade100 : Colors.grey.shade300,
              ),
              duration: const Duration(seconds: 1),
              builder: (context, bgColor, child) => Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: child,
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: _target),
                duration: const Duration(seconds: 1),
                curve: _curve,
                builder: (context, value, child) => Transform.translate(
                  offset: Offset(value * 160 - 80, 0),
                  child: Transform.rotate(
                    angle: value * 2 * math.pi,
                    child: child,
                  ),
                ),
                child: const FlutterLogo(size: 80),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggle,
        icon: const Icon(Icons.play_arrow),
        label: const Text('Animate'),
      ),
    );
  }
}