import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../utils/formatters.dart';
import '../widgets/food_item_dialog.dart';

class FoodMenuScreen extends StatefulWidget {
  const FoodMenuScreen({super.key});

  @override
  State<FoodMenuScreen> createState() => _FoodMenuScreenState();
}

class _FoodMenuScreenState extends State<FoodMenuScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<FoodItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await _db.getAllFoodItems();
    if (!mounted) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addItem() async {
    final newItem = await showFoodItemDialog(context);
    if (newItem == null) return;
    await _db.insertFoodItem(newItem);
    if (!mounted) return;
    _showMessage('Added ${newItem.name}.');
    await _loadItems();
  }

  Future<void> _editItem(FoodItem item) async {
    final updated = await showFoodItemDialog(context, existing: item);
    if (updated == null) return;
    await _db.updateFoodItem(updated);
    if (!mounted) return;
    _showMessage('Updated ${updated.name}.');
    await _loadItems();
  }

  Future<void> _deleteItem(FoodItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        content: const Text(
          'It will be removed from the menu. Saved order plans keep their '
          'copy of this item.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _db.deleteFoodItem(item.id!);
    if (!mounted) return;
    _showMessage('Deleted ${item.name}.');
    await _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty) {
      return const Center(child: Text('No menu items yet. Tap "Add item".'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.fastfood),
            title: Text(item.name),
            subtitle: Text(formatMoney(item.cost)),
            onTap: () => _editItem(item),
            trailing: IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteItem(item),
            ),
          ),
        );
      },
    );
  }
}
