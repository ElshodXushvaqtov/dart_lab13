import 'package:material_ui/material_ui.dart';

const _radius = BorderRadius.all(Radius.circular(24));

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const labels = ['Red', 'Green', 'Blue', 'Amber'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              key: Key('box-$i'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(tag: 'box-$i', index: i, color: color, label: labels[i]),
              )),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(borderRadius: _radius, child: Container(color: color)),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 12,
                    child: _HeroLabel(index: i, label: labels[i], fontSize: 18),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.index,
    required this.color,
    required this.label,
  });

  final String tag;
  final int index;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: tag,
              child: ClipRRect(
                borderRadius: _radius,
                child: Container(height: 300, color: color),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _HeroLabel(index: index, label: label, fontSize: 32),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}

class _HeroLabel extends StatelessWidget {
  const _HeroLabel({required this.index, required this.label, required this.fontSize});

  final int index;
  final String label;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'title-$index',
      child: Material(
        color: Colors.transparent,
        child: Text(
          label,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
    );
  }
}
