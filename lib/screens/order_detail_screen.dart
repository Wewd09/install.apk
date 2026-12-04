import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';

/// Order detail screen (Figma: Order #1042).
class OrderDetailScreen extends StatelessWidget {
  final MockOrder order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Created 20 Nov 2026',
              style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          TagChip(order.tag.isEmpty ? 'BESPOKE' : order.tag),
          const SizedBox(height: 8),
          Text('Linen two-piece suit',
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('1 suit • Natural linen • Made to measure',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          _InfoRow(
            label: 'Fitting scheduled',
            value: 'Today, 2:00 PM',
            trailing: TextButton(onPressed: () {}, child: const Text('Change')),
          ),
          _InfoRow(
            label: 'Customer',
            value: order.customer,
            trailing: TextButton(
                onPressed: () {}, child: const Text('View profile')),
          ),
          _InfoRow(
            label: 'Assigned tailor',
            value: '${order.tailor} • Senior tailor • 4 active orders',
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Payment summary'),
                  _amountRow('Order total', '\$${order.total.toStringAsFixed(2)}'),
                  _amountRow('Paid to date', '\$${order.paid.toStringAsFixed(2)}'),
                  const Divider(height: 20),
                  _amountRow('Balance due',
                      '\$${order.balance.toStringAsFixed(2)}',
                      bold: true),
                  const SizedBox(height: 8),
                  Text('\$200 deposit • Card • Today, 10:24 AM',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Next up: the perfect fit',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text("Confirm measurements at today's fitting."),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: () {}, child: const Text('Edit payment')),
        ],
      ),
    );
  }

  Widget _amountRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const _InfoRow({required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1,
                        color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(value, style: theme.textTheme.titleSmall),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
