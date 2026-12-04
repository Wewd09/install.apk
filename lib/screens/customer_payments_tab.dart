import 'package:flutter/material.dart';

import '../widgets/ui_bits.dart';

/// Customer payments/transactions (Figma: Transactions, Customer view).
class CustomerPaymentsTab extends StatelessWidget {
  const CustomerPaymentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Transactions', style: theme.textTheme.titleLarge),
        Text('Your cash payments', style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Text('November 2026', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            const SectionLabel('Paid in cash • November'),
            const Spacer(),
            TagChip('Cash only', filled: false),
          ],
        ),
        Text('\$200.00', style: theme.textTheme.headlineMedium),
        Text('1 recorded payment • In person at the shop',
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        const SectionLabel('Payment progress'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('01 Deposit recorded',
                          style: theme.textTheme.titleSmall),
                      Text('\$200.00 paid in cash',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: theme.colorScheme.outline),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('02 Balance at pickup',
                          style: theme.textTheme.titleSmall),
                      Text('Amount confirmed in store',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search order or receipt',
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
            ActionChip(label: const Text('Deposits'), onPressed: () {}),
            ActionChip(label: const Text('Balances'), onPressed: () {}),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('All transactions', style: theme.textTheme.titleSmall),
            Text('1 shown • Cash only', style: theme.textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.arrow_downward,
                color: Colors.green),
            title: const Text('Order #1042',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Deposit • Cash • 10:24 AM'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('\$200.00',
                    style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700)),
                TagChip('Recorded', filled: false),
              ],
            ),
            onTap: () {},
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Next payment'),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pay the balance at pickup',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text(
                    'Visit the shop to pay in cash. Staff will record '
                    'your payment and issue a receipt.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
