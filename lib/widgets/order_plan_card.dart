import 'package:flutter/material.dart';

import '../models/order_plan.dart';
import '../utils/formatters.dart';

class OrderPlanCard extends StatelessWidget {
  final OrderPlan plan;
  final bool initiallyExpanded;

  const OrderPlanCard({
    super.key,
    required this.plan,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final itemCount = plan.items.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(Icons.receipt_long, color: theme.colorScheme.primary),
        title: Text(
          formatDisplayDate(plan.date),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$itemCount item${itemCount == 1 ? '' : 's'} · '
          '${formatMoney(plan.totalCost)} of ${formatMoney(plan.targetCost)}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          for (final item in plan.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text(item.name)),
                  Text(formatMoney(item.cost)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
