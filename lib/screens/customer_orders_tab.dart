import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';
import 'order_detail_screen.dart';

/// Customer "My orders" tab.
class CustomerOrdersTab extends StatelessWidget {
  const CustomerOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('My orders', style: theme.textTheme.titleLarge),
        Text('All your tailoring orders in one place.',
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (final o in mockOrders)
                ListTile(
                  leading: const Icon(Icons.checkroom_outlined),
                  title: Text('${o.description} • ${o.id}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      'Total \$${o.total.toStringAsFixed(2)} • '
                      'Balance \$${o.balance.toStringAsFixed(2)}'),
                  trailing: TagChip(
                      o.tag.isEmpty ? 'Active' : o.tag,
                      filled: false),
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
