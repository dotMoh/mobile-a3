import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/order_plan_card.dart';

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
            OrderPlanCard(key: ValueKey('plan-${plan.id}'), plan: plan),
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
    );
  }
}
