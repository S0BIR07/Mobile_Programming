import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _springController =
      AnimationController.unbounded(vsync: this);
  late final AnimationController _dropController =
      AnimationController.unbounded(vsync: this);

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _springAnim =
      const AlwaysStoppedAnimation(Alignment.center);
  double _ballY = 0.0; // 0 = top, 1 = bottom

  @override
  void initState() {
    super.initState();
    _springController.addListener(() {
      setState(() => _dragAlignment = _springAnim.value);
    });
    _dropController.addListener(() {
      setState(() => _ballY = _dropController.value);
    });
    _dropController.addStatusListener((status) {
      if (status == AnimationStatus.completed && _ballY >= 0.99) {
        const bounceSpring = SpringDescription(mass: 1, stiffness: 220, damping: 10);
        _dropController.animateWith(
          SpringSimulation(bounceSpring, 1.0, 0.85, -3.5),
        );
      }
    });
  }

  @override
  void dispose() {
    _springController.dispose();
    _dropController.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _springAnim = _springController.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _springController.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _dropController.stop();
    _dropController.value = 0.0;
    _dropController.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Physics: spring & gravity'),
        actions: [
          TextButton.icon(
            onPressed: _dropBall,
            icon: const Icon(Icons.arrow_downward),
            label: const Text('Drop'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Align(
            alignment: Alignment(0.8, -0.85 + (_ballY * 1.7)),
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.deepOrange,
            ),
          ),
          GestureDetector(
            onPanDown: (_) => _springController.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}