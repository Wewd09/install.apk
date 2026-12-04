import 'package:flutter/material.dart';

import '../widgets/ui_bits.dart';

/// Expense detail screen (Figma: Expense #0024).
class ExpenseDetailScreen extends StatelessWidget {
  const ExpenseDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Expense #0024')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Recorded 24 Nov 2026', style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          const TagChip('MATERIALS / SHOP EXPENSE'),
          const SizedBox(height: 8),
          Text('City Fabrics', style: theme.textTheme.headlineSmall),
          Text('-\$120.00',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(color: theme.colorScheme.error)),
          Text('Cash paid out', style: theme.textTheme.bodySmall),
          const SizedBox(height: 20),
          _row('PAID TO / SUPPLIER', 'City Fabrics',
              subtitle: 'Fabric and sewing supplies'),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Expense details'),
                  _detail('Category', 'Materials'),
                  _detail('Paid on', '24 Nov 2026 • 09:48 AM'),
                  _detail('Payment method', 'Cash • In person'),
                  _detail('Total paid', '\$120.00'),
                  const SizedBox(height: 8),
                  const SectionLabel('Receipt'),
                  Row(
                    children: [
                      const Icon(Icons.receipt_long_outlined, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('No receipt attached',
                            style: theme.textTheme.bodyMedium),
                      ),
                      TextButton(
                          onPressed: () {},
                          child: const Text('Add receipt')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Note'),
                  Text('Materials purchased for shop use.',
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text('Internal record • Owner and staff only',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
              onPressed: () {}, child: const Text('Edit expense')),
        ],
      ),
    );
  }

  Widget _row(String label, String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade600)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 18)),
        if (subtitle != null)
          Text(subtitle, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value)],
      ),
    );
  }
}
