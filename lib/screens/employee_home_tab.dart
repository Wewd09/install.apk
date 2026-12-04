import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../widgets/ui_bits.dart';
import 'employee_transactions_screen.dart';
import 'order_detail_screen.dart';

/// Shop Staff dashboard (Figma: Needlefull / Shop Staff).
class EmployeeHomeTab extends StatelessWidget {
  final AppUser user;

  const EmployeeHomeTab({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstName = user.displayName?.split(' ').first ?? 'Staff';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GreetingHeader(
                greeting: 'Good morning',
                name: firstName,
                date: 'Tuesday, 24 November'),
            TagChip('On shift', filled: true),
          ],
        ),
        const SizedBox(height: 4),
        Text("Let's make a great fit.",
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.colorScheme.primary)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: StatCard(value: '04', label: 'Assigned orders')),
            const SizedBox(width: 8),
            Expanded(child: StatCard(value: '02', label: 'Due today')),
            const SizedBox(width: 8),
            Expanded(child: StatCard(value: '01', label: 'Fitting')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_note),
                label: const Text('Update order'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const EmployeeTransactionsScreen())),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Record payment'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const SectionLabel('Next appointment'),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Text('O')),
            title: const Text('Olivia Bennett',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Linen suit fitting • #1042'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('2:00 PM', style: theme.textTheme.titleSmall),
                Text('Today • 30 min', style: theme.textTheme.labelSmall),
              ],
            ),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    OrderDetailScreen(order: mockOrders.first))),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('My priorities', style: theme.textTheme.titleSmall),
            TextButton(onPressed: () {}, child: const Text('View all 4')),
          ],
        ),
        Card(
          child: Column(
            children: [
              for (final o in mockOrders.take(2))
                ListTile(
                  leading: CircleAvatar(
                      child: Text(o.customer.isNotEmpty ? o.customer[0] : '?')),
                  title: Text(o.customer,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      '${o.description} • ${o.id}\n${o.tag} • ${o.time}'),
                  isThreeLine: true,
                  trailing: TagChip(o.status),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(order: o))),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text('1 customer is waiting for a reply',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Nora: Can we shorten the sleeves a little?'),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
      ],
    );
  }
}
