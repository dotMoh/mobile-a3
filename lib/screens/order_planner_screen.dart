import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';

class OrderPlannerScreen extends StatefulWidget {
  final OrderPlan? existingPlan;

  const OrderPlannerScreen({super.key, this.existingPlan});

  bool get isEditing => existingPlan != null;

  @override
  State<OrderPlannerScreen> createState() => _OrderPlannerScreenState();
}

class _OrderPlannerScreenState extends State<OrderPlannerScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _targetController = TextEditingController();
  final Set<int> _selectedIds = {};

  List<FoodItem> _menu = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    if (plan != null) {
      _targetController.text = plan.targetCost.toStringAsFixed(2);
      _selectedDate = plan.date;
      _selectedIds.addAll(
        plan.items.map((item) => item.foodItemId).whereType<int>(),
      );
    }
    _loadMenu();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _loadMenu() async {
    final items = await _db.getAllFoodItems();
    if (!mounted) return;
    setState(() {
      _menu = items;
      _selectedIds.retainWhere((id) => items.any((item) => item.id == id));
      _isLoading = false;
    });
  }

  double? get _targetCost {
    final value = double.tryParse(_targetController.text);
    return (value == null || value <= 0) ? null : value;
  }

  List<FoodItem> get _selectedItems =>
      _menu.where((item) => _selectedIds.contains(item.id)).toList();

  double get _totalCost =>
      _selectedItems.fold(0.0, (sum, item) => sum + item.cost);

  bool get _isOverTarget {
    final target = _targetCost;
    return target != null && exceedsLimit(_totalCost, target);
  }

  void _toggleItem(FoodItem item, bool selected) {
    if (!selected) {
      setState(() => _selectedIds.remove(item.id));
      return;
    }

    final target = _targetCost;
    if (target == null) {
      _showMessage('Enter a target cost before picking items.');
      return;
    }

    final newTotal = _totalCost + item.cost;
    if (exceedsLimit(newTotal, target)) {
      _showMessage(
        "Can't add ${item.name}: the total would be ${formatMoney(newTotal)}, "
        'which is over your ${formatMoney(target)} target.',
      );
      return;
    }

    setState(() => _selectedIds.add(item.id!));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pick the order date',
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _canSave =>
      !_isSaving &&
      _targetCost != null &&
      _selectedIds.isNotEmpty &&
      !_isOverTarget;

  Future<void> _savePlan() async {
    final target = _targetCost;
    if (!_canSave || target == null) return;

    final existing = await _db.getOrderPlanByDate(_selectedDate);
    if (!mounted) return;
    if (existing != null && existing.id != widget.existingPlan?.id) {
      _showMessage(
        'A plan already exists for ${formatDisplayDate(_selectedDate)}. '
        'Edit it from the Plans tab.',
      );
      return;
    }

    setState(() => _isSaving = true);
    final plan = OrderPlan(
      id: widget.existingPlan?.id,
      date: _selectedDate,
      targetCost: target,
      items: _selectedItems.map(PlanItem.fromFoodItem).toList(),
    );

    if (widget.isEditing) {
      await _db.updateOrderPlan(plan);
      if (!mounted) return;
      Navigator.of(context).pop(true);
      return;
    }

    await _db.insertOrderPlan(plan);
    if (!mounted) return;

    _showMessage('Order plan saved for ${formatDisplayDate(_selectedDate)}.');
    setState(() {
      _selectedIds.clear();
      _isSaving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.isEditing
          ? AppBar(title: const Text('Edit order plan'))
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                _buildTargetAndDate(context),
                _buildBudgetSummary(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    'Choose items',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                for (final item in _menu) _buildMenuTile(context, item),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _canSave ? _savePlan : null,
        backgroundColor: _canSave ? null : Theme.of(context).disabledColor,
        icon: const Icon(Icons.save),
        label: Text(widget.isEditing ? 'Update plan' : 'Save plan'),
      ),
    );
  }

  Widget _buildTargetAndDate(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          TextField(
            controller: _targetController,
            decoration: const InputDecoration(
              labelText: 'Target cost per day',
              prefixText: '\$ ',
              border: OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            onChanged: (_) => setState(() {}),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today),
            title: const Text('Order date'),
            subtitle: Text(formatDisplayDate(_selectedDate)),
            trailing: TextButton(
              onPressed: _pickDate,
              child: const Text('Change'),
            ),
            onTap: _pickDate,
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetSummary(BuildContext context) {
    final theme = Theme.of(context);
    final target = _targetCost;
    final total = _totalCost;

    final String status;
    final Color statusColor;
    if (target == null) {
      status = 'Enter a target cost to start picking items.';
      statusColor = theme.colorScheme.onSurfaceVariant;
    } else if (_isOverTarget) {
      status = 'Over target by ${formatMoney(total - target)}. '
          'Remove an item or raise the target.';
      statusColor = theme.colorScheme.error;
    } else {
      status = '${formatMoney(target - total)} left to spend';
      statusColor = theme.colorScheme.secondary;
    }

    final progress =
        target == null ? 0.0 : (total / target).clamp(0.0, 1.0).toDouble();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Total', style: theme.textTheme.titleMedium),
                const Spacer(),
                Text(
                  target == null
                      ? formatMoney(total)
                      : '${formatMoney(total)} / ${formatMoney(target)}',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: _isOverTarget
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(status, style: TextStyle(color: statusColor)),
            Text('${_selectedIds.length} item(s) selected'),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, FoodItem item) {
    final isSelected = _selectedIds.contains(item.id);
    final target = _targetCost;
    final wouldExceed = target != null &&
        !isSelected &&
        exceedsLimit(_totalCost + item.cost, target);
    final mutedColor = Theme.of(context).disabledColor;

    return CheckboxListTile(
      value: isSelected,
      onChanged: (checked) => _toggleItem(item, checked ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        item.name,
        style: wouldExceed ? TextStyle(color: mutedColor) : null,
      ),
      secondary: Text(
        formatMoney(item.cost),
        style: wouldExceed ? TextStyle(color: mutedColor) : null,
      ),
    );
  }
}
