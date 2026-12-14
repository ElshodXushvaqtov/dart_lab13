import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:lottie/lottie.dart' show Lottie;
import 'package:rive/rive.dart'
    show Artboard, RiveAnimation, SMIInput, SMITrigger, StateMachineController;

const kLottieFile = 'assets/lottie/heart.json';
const kRiveFile = 'assets/rive/switch.riv';
const kRiveStateMachine = 'Simple SM';
const kRiveInput = 'Toggle';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;

  StateMachineController? _riveController;
  SMIInput<bool>? _riveInput;
  late final Future<bool> _riveExists =
      rootBundle.load(kRiveFile).then((_) => true, onError: (_) => false);

  @override
  void dispose() {
    _lottie.dispose();
    _riveController?.dispose();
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
    final controller = StateMachineController.fromArtboard(artboard, kRiveStateMachine);
    if (controller == null) {
      debugPrint('Rive: no state machine named "$kRiveStateMachine" in $kRiveFile');
      return;
    }
    artboard.addController(controller);
    _riveController = controller;
    _riveInput = controller.findInput<bool>(kRiveInput);
    if (_riveInput == null) debugPrint('Rive: no input named "$kRiveInput"');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _driveRive() {
    final input = _riveInput;
    if (input is SMITrigger) {
      input.fire();
    } else if (input != null) {
      setState(() => input.value = !input.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final input = _riveInput;
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON. Tap the heart.'),
          GestureDetector(
            onTap: _toggleLike,
            child: Lottie.asset(
              kLottieFile,
              controller: _lottie,
              height: 200,
              onLoaded: (composition) {
                _lottie.duration = composition.duration;
              },
              errorBuilder: (context, error, stack) => const _Missing(kLottieFile),
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Not liked')),
          const SizedBox(height: 32),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: FutureBuilder<bool>(
              future: _riveExists,
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                if (!snap.data!) return const _Missing(kRiveFile);
                return RiveAnimation.asset(
                  kRiveFile,
                  fit: BoxFit.contain,
                  onInit: _onRiveInit,
                );
              },
            ),
          ),
          Center(
            child: FilledButton(
              onPressed: input == null ? null : _driveRive,
              child: Text(input is SMITrigger
                  ? 'Fire "$kRiveInput"'
                  : 'Toggle "$kRiveInput" (${input?.value ?? '-'})'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing(this.path);
  final String path;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 120,
        child: Center(child: Text('Add $path (see NOTES.md)', textAlign: TextAlign.center)),
      );
}
