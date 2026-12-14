import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class ShoppingItem {
  ShoppingItem(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key, this.grid = false});

  final bool grid;

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 300);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _text = TextEditingController();
  final _items = <ShoppingItem>[
    ShoppingItem('Milk', '2 litres'),
    ShoppingItem('Bread', 'whole wheat'),
    ShoppingItem('Rice', '1 kg'),
    ShoppingItem('Apples', '6 green'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _insertAt(int index) {
    if (widget.grid) {
      _gridKey.currentState!.insertItem(index, duration: _duration);
    } else {
      _listKey.currentState!.insertItem(index, duration: _duration);
    }
  }

  void _removeAt(int index) {
    final removed = _items[index];
    setState(() => _items.removeAt(index));
    Widget builder(BuildContext context, Animation<double> animation) =>
        _buildItem(removed, animation, removing: true);
    if (widget.grid) {
      _gridKey.currentState!.removeItem(index, builder, duration: _duration);
    } else {
      _listKey.currentState!.removeItem(index, builder, duration: _duration);
    }
  }

  void _add() {
    final raw = _text.text.trim();
    if (raw.isEmpty) return;
    final comma = raw.indexOf(',');
    final name = comma < 0 ? raw : raw.substring(0, comma).trim();
    final note = comma < 0 ? 'just added' : raw.substring(comma + 1).trim();
    setState(() => _items.insert(0, ShoppingItem(name, note)));
    _insertAt(0);
    _text.clear();
  }

  Future<void> _clearAll() async {
    if (_clearing) return;
    setState(() => _clearing = true);
    while (_items.isNotEmpty) {
      _removeAt(_items.length - 1);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;
    }
    setState(() => _clearing = false);
  }

  Widget _row(ShoppingItem item, {required bool removing}) {
    return Card(
      child: ListTile(
        leading: widget.grid
            ? null
            : CustomPaint(
                size: const Size.square(28),
                painter: DashedCirclePainter(Theme.of(context).colorScheme.outline),
              ),
        title: Text(item.name),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(
                tooltip: 'Remove ${item.name}',
                icon: const Icon(Icons.close),
                onPressed: () => _removeAt(_items.indexOf(item)),
              ),
      ),
    );
  }

  Widget _buildItem(ShoppingItem item, Animation<double> animation, {bool removing = false}) {
    final row = _row(item, removing: removing);
    if (!removing) {
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: row,
      );
    }
    return FadeTransition(
      opacity: animation,
      child: widget.grid
          ? ScaleTransition(scale: animation, child: row)
          : SizeTransition(sizeFactor: animation, child: row),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.grid ? 'Shopping grid' : 'Shopping list'),
        actions: [
          TextButton(
            onPressed: count == 0 || _clearing ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: widget.grid
                ? AnimatedGrid(
                    key: _gridKey,
                    padding: const EdgeInsets.all(8),
                    initialItemCount: _items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.2,
                    ),
                    itemBuilder: (context, index, animation) => _buildItem(_items[index], animation),
                  )
                : AnimatedList(
                    key: _listKey,
                    padding: const EdgeInsets.all(8),
                    initialItemCount: _items.length,
                    itemBuilder: (context, index, animation) => _buildItem(_items[index], animation),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                count == 0 ? 'Your list is empty. Add something above.' : '$count ${count == 1 ? 'item' : 'items'}',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashedCirclePainter extends CustomPainter {
  DashedCirclePainter(this.color);

  final Color color;

  static const dashes = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const step = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * step, step * 0.6, false, paint);
    }
  }

  @override
  bool shouldRepaint(DashedCirclePainter oldDelegate) => oldDelegate.color != color;
}
