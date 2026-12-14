import 'package:material_ui/material_ui.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedPadding(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                padding: EdgeInsets.all(_big ? 16 : 4),
                child: AnimatedContainer(
                  key: const Key('implicit-box'),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                  width: _big ? 220 : 100,
                  height: _big ? 220 : 100,
                  decoration: BoxDecoration(
                    color: _big ? Colors.teal : Colors.orange,
                    borderRadius: BorderRadius.circular(_big ? 48 : 8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 240,
                height: 40,
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: const Icon(Icons.directions_run, size: 32),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                style: _big
                    ? const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.teal)
                    : const TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: Colors.grey),
                child: const Text('Styled text'),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () => setState(() => _count--),
                  ),
                  SizedBox(
                    width: 64,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(scale: animation, child: child),
                        ),
                        child: Text(
                          '$_count',
                          key: ValueKey(_count),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => setState(() => _count++),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
