import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/order_plan_card.dart';
import 'order_planner_screen.dart';

class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<OrderPlan> _plans = [];
  bool _isLoading = true;

  DateTime _queryDate = DateTime.now();
  bool _hasSearched = false;
  OrderPlan? _queryResult;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final plans = await _db.getAllOrderPlans();
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _isLoading = false;
    });
  }

  Future<void> _pickQueryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _queryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Find the plan for',
    );
    if (picked != null) {
      setState(() {
        _queryDate = picked;
        _hasSearched = false;
      });
    }
  }

  Future<void> _searchByDate() async {
    final plan = await _db.getOrderPlanByDate(_queryDate);
    if (!mounted) return;
    setState(() {
      _queryResult = plan;
      _hasSearched = true;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refresh() async {
    await _loadPlans();
    if (_hasSearched) await _searchByDate();
  }

  Future<void> _editPlan(OrderPlan plan) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OrderPlannerScreen(existingPlan: plan),
      ),
    );
    if (updated != true || !mounted) return;
    _showMessage('Order plan updated.');
    await _refresh();
  }

  Future<void> _deletePlan(OrderPlan plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete order plan?'),
        content: Text(
          'The plan for ${formatDisplayDate(plan.date)} will be deleted.',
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

    await _db.deleteOrderPlan(plan.id!);
    if (!mounted) return;
    _showMessage('Order plan deleted.');
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Find a plan by date', style: titleStyle),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickQueryDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(formatDisplayDate(_queryDate)),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: _searchByDate,
              icon: const Icon(Icons.search),
              label: const Text('Search'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_hasSearched) _buildQueryResult(),
        const SizedBox(height: 24),
        Text('All order plans (newest first)', style: titleStyle),
        const SizedBox(height: 8),
        if (_plans.isEmpty)
          const Text('No plans saved yet. Create one in the Plan tab.')
        else
          for (final plan in _plans)
            OrderPlanCard(
              key: ValueKey('plan-${plan.id}'),
              plan: plan,
              onEdit: () => _editPlan(plan),
              onDelete: () => _deletePlan(plan),
            ),
      ],
    );
  }

  Widget _buildQueryResult() {
    final result = _queryResult;
    if (result == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.search_off),
          title: Text(
            'No order plan found for ${formatDisplayDate(_queryDate)}.',
          ),
        ),
      );
    }
    return OrderPlanCard(
      key: ValueKey('result-${result.id}'),
      plan: result,
      initiallyExpanded: true,
      onEdit: () => _editPlan(result),
      onDelete: () => _deletePlan(result),
    );
  }
}
