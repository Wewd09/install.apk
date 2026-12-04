import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../widgets/ui_bits.dart';
import 'order_detail_screen.dart';

/// Shop Manager dashboard (Figma: Needlefull / Shop Manager).
class AdminHomeTab extends StatelessWidget {
  final AppUser user;

  const AdminHomeTab({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstName = user.displayName?.split(' ').first ?? 'Manager';
    final dueToday = mockOrders.where((o) => o.tag.isNotEmpty).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GreetingHeader(
            greeting: 'Good morning', name: firstName, date: 'Tuesday, 24 November'),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Collected today'),
                Text('\$1,280.00', style: theme.textTheme.headlineMedium),
                Text('12.4% vs. yesterday',
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary)),
                const SizedBox(height: 4),
                Text('8 payments received', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('New order'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Record payment'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: StatCard(value: '24', label: 'Active orders', badge: '+3 new')),
            const SizedBox(width: 8),
            Expanded(child: StatCard(value: '06', label: 'Ready for pickup')),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Due today', style: theme.textTheme.titleSmall),
            TextButton(onPressed: () {}, child: const Text('View all')),
          ],
        ),
        Card(
          child: Column(
            children: [
              for (final o in dueToday)
                ListTile(
                  leading: CircleAvatar(
                    child: Text(o.customer.isNotEmpty ? o.customer[0] : '?'),
                  ),
                  title: Text(o.customer,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${o.description} • ${o.id}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TagChip(o.tag),
                      const SizedBox(height: 4),
                      Text(o.time, style: theme.textTheme.bodySmall),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(order: o)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text('3 conversations need a reply',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Keep your customers in the loop.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ),
      ],
    );
  }
}
