import 'package:flutter/material.dart';

import '../models/order_plan.dart';
import '../utils/formatters.dart';

class OrderPlanCard extends StatelessWidget {
  final OrderPlan plan;
  final bool initiallyExpanded;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const OrderPlanCard({
    super.key,
    required this.plan,
    this.initiallyExpanded = false,
    this.onEdit,
    this.onDelete,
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
          if (onEdit != null || onDelete != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onEdit != null)
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                if (onDelete != null)
                  TextButton.icon(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
