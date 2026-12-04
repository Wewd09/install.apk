import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';
import 'expense_detail_screen.dart';
import 'order_detail_screen.dart';

/// Transactions tab (Figma: Transactions).
class AdminTransactionsTab extends StatelessWidget {
  const AdminTransactionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var lastDay = '';
    return Column(
      children: [
        Expanded(
          child: ListView(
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
                      const SectionLabel('Cash received • shown transactions'),
                      Text('\$730.00',
                          style: theme.textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.payments_outlined, size: 16),
                          const SizedBox(width: 4),
                          Text('3 payments', style: theme.textTheme.bodySmall),
                          const SizedBox(width: 12),
                          Text('•', style: theme.textTheme.bodySmall),
                          const SizedBox(width: 12),
                          Text('\$120.00 paid out',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _cashBar(context, received: 730, paidOut: 120),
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
                  ChoiceChip(label: const Text('All'), selected: true, onSelected: (_) {}),
                  ActionChip(label: const Text('Payments'), onPressed: () {}),
                  ActionChip(label: const Text('Expenses'), onPressed: () {}),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('All transactions',
                      style: theme.textTheme.titleSmall),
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
                          if (t.subtitle.toLowerCase().contains('materials')) {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => const ExpenseDetailScreen()));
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
        ),
      ],
    );
  }

  Widget _cashBar(BuildContext context,
      {required double received, required double paidOut}) {
    final total = received + paidOut;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 10,
        child: Row(
          children: [
            Expanded(
              flex: (received / total * 100).round(),
              child: Container(color: Theme.of(context).colorScheme.primary),
            ),
            Expanded(
              flex: (paidOut / total * 100).round(),
              child: Container(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ),
      ),
    );
  }
}
