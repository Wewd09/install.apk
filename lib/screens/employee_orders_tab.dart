import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';
import 'order_detail_screen.dart';

/// "My orders" tab — the staff member's assigned orders.
class EmployeeOrdersTab extends StatelessWidget {
  const EmployeeOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('My orders', style: theme.textTheme.titleLarge),
        Text('Orders assigned to you.',
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(label: const Text('All'), selected: true, onSelected: (_) {}),
            ActionChip(label: const Text('Fitting'), onPressed: () {}),
            ActionChip(label: const Text('Due today'), onPressed: () {}),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (final o in mockOrders)
                ListTile(
                  leading: CircleAvatar(
                      child: Text(o.customer.isNotEmpty ? o.customer[0] : '?')),
                  title: Text('${o.customer} • ${o.id}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${o.description} • ${o.tailor}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TagChip(o.status.isEmpty ? 'Active' : o.status),
                      if (o.time.isNotEmpty)
                        Text(o.time, style: theme.textTheme.labelSmall),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(order: o))),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
