import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  void _openDialog() {
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade scale'),
        content: const Text('This dialog fades and scales in with showModal.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          IconButton(
            tooltip: 'Onboarding (shared axis)',
            icon: const Icon(Icons.swipe),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const OnboardingScreen())),
          ),
          IconButton(
            tooltip: 'Dialog (fade scale)',
            icon: const Icon(Icons.open_in_new),
            onPressed: _openDialog,
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0 ? const Inbox(key: ValueKey('inbox')) : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) => ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: Text('No starred messages'));
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = [
    (Icons.waving_hand, 'Welcome', 'Motion Lab shows ten kinds of Flutter animation.'),
    (Icons.touch_app, 'Explore', 'Open a demo from the home list and play with it.'),
    (Icons.check_circle, 'Ready', 'Slow everything down with timeDilation to watch closely.'),
  ];

  int _step = 0;
  bool _back = false;

  void _go(int delta) => setState(() {
        _back = delta < 0;
        _step += delta;
      });

  @override
  Widget build(BuildContext context) {
    final (icon, title, text) = _steps[_step];
    final last = _step == _steps.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text('Onboarding ${_step + 1} / ${_steps.length}')),
      body: PageTransitionSwitcher(
        reverse: _back,
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        ),
        child: Center(
          key: ValueKey(_step),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 96, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 24),
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                Text(text, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: _step == 0 ? null : () => _go(-1), child: const Text('Back')),
              FilledButton(
                onPressed: last ? () => Navigator.of(context).pop() : () => _go(1),
                child: Text(last ? 'Done' : 'Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
