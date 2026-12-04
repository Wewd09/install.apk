import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';
import 'expense_detail_screen.dart';
import 'order_detail_screen.dart';

/// Staff transactions — record in-person cash payments/expenses
/// (Figma: Transactions, Staff view).
class EmployeeTransactionsScreen extends StatelessWidget {
  const EmployeeTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var lastDay = '';
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('November 2026', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SectionLabel('Cash received • shown transactions'),
                      TagChip('Cash only', filled: false),
                    ],
                  ),
                  Text('\$730.00', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('4 recorded entries',
                          style: theme.textTheme.bodySmall),
                      const Spacer(),
                      Text('3 payments • \$120.00 paid out',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Cash handling',
                          style: theme.textTheme.labelMedium),
                      Row(
                        children: [
                          Text('Received ',
                              style: theme.textTheme.labelSmall),
                          Text('\$730',
                              style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(width: 12),
                          Text('Paid out ',
                              style: theme.textTheme.labelSmall),
                          Text('\$120',
                              style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      height: 10,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 86,
                            child: Container(
                                color:
                                    theme.colorScheme.primary),
                          ),
                          Expanded(
                            flex: 14,
                            child: Container(
                                color: theme.colorScheme.error),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: 'Search name or order ID',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                  label: const Text('All'),
                  selected: true,
                  onSelected: (_) {}),
              ActionChip(
                  label: const Text('Payments'), onPressed: () {}),
              ActionChip(
                  label: const Text('Expenses'), onPressed: () {}),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('All transactions', style: theme.textTheme.titleSmall),
              Text('4 shown • Cash only',
                  style: theme.textTheme.labelSmall),
            ],
          ),
          Text('2 payments • 1 expense',
              style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final t in mockTransactions) ...[
                  if (t.day != lastDay) ...[
                    Builder(builder: (context) {
                      lastDay = t.day;
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(t.day,
                              style: theme.textTheme.labelMedium),
                        ),
                      );
                    }),
                  ],
                  ListTile(
                    leading: Icon(
                      t.amount >= 0
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: t.amount >= 0
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                    title: Text(t.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(t.subtitle),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${t.amount >= 0 ? '+' : '-'}\$${t.amount.abs().toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: t.amount >= 0
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error,
                          ),
                        ),
                        if (t.time.isNotEmpty)
                          Text(t.time,
                              style: theme.textTheme.labelSmall),
                      ],
                    ),
                    onTap: () {
                      if (t.subtitle
                          .toLowerCase()
                          .contains('materials')) {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) =>
                                const ExpenseDetailScreen()));
                      } else {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(
                                order: mockOrders.firstWhere(
                                    (o) => o.id == '#1042'))));
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
