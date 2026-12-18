import 'package:flutter/material.dart';

import '../models/item.dart';
import '../state/items_store.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key, required this.store});

  final ItemsStore store;

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  late Future<List<Item>> _itemsFuture;
  bool _showGrid = false;

  @override
  void initState() {
    super.initState();
    _itemsFuture = widget.store.refresh();
  }

  void _retry() {
    setState(() => _itemsFuture = widget.store.refresh());
  }

  Future<void> _openForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemFormScreen(store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beauty Products'),
        actions: [
          IconButton(
            tooltip: _showGrid ? 'Show list' : 'Show grid',
            onPressed: () => setState(() => _showGrid = !_showGrid),
            icon: Icon(_showGrid ? Icons.list : Icons.grid_view),
          ),
          IconButton(
            tooltip: 'Refresh items',
            onPressed: _retry,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          if (widget.store.itemsFuture != null &&
              !identical(_itemsFuture, widget.store.itemsFuture)) {
            _itemsFuture = widget.store.itemsFuture!;
          }
          return FutureBuilder<List<Item>>(
            future: _itemsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.cloud_off, size: 48, color: colors.error),
                        const SizedBox(height: 12),
                        const Text(
                          'Could not load products. Check your connection and try again.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _retry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 52,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      const Text('No products yet. Add your first product.'),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _openForm,
                        icon: const Icon(Icons.add),
                        label: const Text('Add product'),
                      ),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _retry(),
                child: _showGrid
                    ? GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.82,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            _itemCard(items[index], grid: true),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            _itemCard(items[index]),
                      ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _itemCard(Item item, {bool grid = false}) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ItemDetailScreen(
              store: widget.store,
              item: item,
            ),
          ),
        ),
        child: grid
            ? Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_bag, size: 38, color: colors.primary),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${item.price.toStringAsFixed(2)}',
                      style: TextStyle(color: colors.primary),
                    ),
                  ],
                ),
              )
            : ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.shopping_bag,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                title: Text(item.title),
                subtitle: Text(
                  item.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }
}