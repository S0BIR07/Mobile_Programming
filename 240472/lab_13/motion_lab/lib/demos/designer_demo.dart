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
  SMIInput<bool>? _riveBool;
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
        : 'bumpy';
    final controller = StateMachineController.fromArtboard(artboard, smName);
    if (controller != null) {
      artboard.addController(controller);
      for (final input in controller.inputs) {
        if (input is SMIInput<bool>) _riveBool = input;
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
          Text(
            _liked ? 'Lottie: Liked (tap to unlike)' : 'Lottie: Tap circle to like',
            style: Theme.of(context).textTheme.titleMedium,
          ),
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
          const Divider(height: 32),
          Text(
            'Rive: State Machine Asset',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/button.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              if (_riveBool != null) {
                _riveBool!.value = !_riveBool!.value;
              }
              _riveTrigger?.fire();
            },
            icon: const Icon(Icons.bolt),
            label: const Text('Trigger Rive State Machine'),
          ),
        ],
      ),
    );
  }
}