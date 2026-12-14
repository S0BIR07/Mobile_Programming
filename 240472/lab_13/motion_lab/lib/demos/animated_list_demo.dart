import 'package:flutter/material.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _controller = TextEditingController();
  final _items = <String>['Item 1', 'Item 2', 'Item 3'];
  int _next = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addItem([String? customText]) {
    final text = (customText ?? _controller.text).trim();
    final label = text.isEmpty ? 'Item ${_next++}' : text;
    if (text.isNotEmpty) _controller.clear();

    setState(() {
      _items.insert(0, label);
    });
    _listKey.currentState!.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _remove(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    setState(() {});
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Future<void> _clearAll() async {
    while (_items.isNotEmpty && mounted) {
      _remove(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
  }

  Widget _buildItem(
    String item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    final slide = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: slide,
          child: Card(
            child: ListTile(
              title: Text(item),
              subtitle: Text(removing ? 'removing...' : 'in shopping list'),
              trailing: removing
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => _remove(_items.indexOf(item)),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _addItem(),
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) =>
                      _buildItem(_items[index], animation),
                ),
                if (_items.isEmpty)
                  const Center(child: Text('Your shopping list is empty.')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _items.isEmpty ? 'No items' : '${_items.length} items',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addItem(),
        child: const Icon(Icons.add),
      ),
    );
  }
}