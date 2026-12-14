import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;
  SMIInput<bool>? _riveToggle;
  SMITrigger? _riveTrigger;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  void _toggleLike() {
    if (_liked) {
      _lottie.reverse();
    } else {
      _lottie.forward();
    }
    setState(() => _liked = !_liked);
  }

  void _onRiveInit(Artboard artboard) {
    final smName = artboard.stateMachines.isNotEmpty
        ? artboard.stateMachines.first.name
        : 'State Machine 1';
    final controller = StateMachineController.fromArtboard(artboard, smName);
    if (controller != null) {
      artboard.addController(controller);
      for (final input in controller.inputs) {
        if (input is SMIInput<bool>) _riveToggle = input;
        if (input is SMITrigger) _riveTrigger = input;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie Like Button (tap to toggle forward/reverse)'),
          GestureDetector(
            onTap: _toggleLike,
            child: Lottie.asset(
              'assets/lottie/like.json',
              controller: _lottie,
              height: 180,
              onLoaded: (composition) {
                _lottie.duration = composition.duration;
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive State Machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/button.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              if (_riveToggle != null) {
                _riveToggle!.value = !_riveToggle!.value;
              }
              _riveTrigger?.fire();
            },
            child: const Text('Trigger Rive State Machine Input'),
          ),
        ],
      ),
    );
  }
}