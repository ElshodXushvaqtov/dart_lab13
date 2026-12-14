import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  static const curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  double _target = 0;
  Curve _curve = Curves.linear;

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: Colors.grey.shade300,
            end: _target == 0 ? Colors.grey.shade300 : Colors.teal.shade200,
          ),
          duration: const Duration(seconds: 1),
          builder: (context, color, child) => Container(
            width: 320,
            height: 160,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
            alignment: Alignment.center,
            child: child,
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _target),
            duration: const Duration(seconds: 1),
            curve: _curve,
            builder: (context, value, child) => Transform.translate(
              offset: Offset(value * 160 - 80, 0),
              child: Transform.rotate(angle: value * 2 * math.pi, child: child),
            ),
            child: const FlutterLogo(size: 80),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Curve: '),
              DropdownButton<Curve>(
                value: _curve,
                items: [
                  for (final e in curves.entries) DropdownMenuItem(value: e.value, child: Text(e.key)),
                ],
                onChanged: (c) => c == null ? null : _run(c),
              ),
              const SizedBox(width: 16),
              FilledButton(onPressed: () => _run(_curve), child: const Text('Play')),
            ],
          ),
        ),
      ),
    );
  }
}
