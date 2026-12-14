import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(vsync: this);
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(Alignment.center);

  late final AnimationController _drop = AnimationController(vsync: this);
  bool _bouncing = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));
    _drop.addStatusListener(_onDropStatus);
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller.drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(pixelsPerSecond.dx / size.width, pixelsPerSecond.dy / size.height).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _bouncing = false;
    _drop.value = 0;
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  void _onDropStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _bouncing) return;
    _bouncing = true;
    const spring = SpringDescription(mass: 1, stiffness: 300, damping: 8);
    _drop.animateWith(SpringSimulation(spring, 1, 1, -1.5));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring and gravity')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) => _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(child: Padding(padding: EdgeInsets.all(24), child: FlutterLogo(size: 96))),
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _drop,
              builder: (context, child) => Align(
                alignment: Alignment(0.85, -1 + 2 * _drop.value),
                child: child,
              ),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: Colors.deepOrange, shape: BoxShape.circle),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
