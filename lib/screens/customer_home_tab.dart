import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../widgets/ui_bits.dart';
import 'chat_screen.dart';
import 'order_detail_screen.dart';

/// Shop Customer dashboard (Figma: Needlefull / Shop Customer).
class CustomerHomeTab extends StatelessWidget {
  final AppUser user;

  const CustomerHomeTab({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstName = user.displayName?.split(' ').first ?? 'Customer';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GreetingHeader(
            greeting: 'Good morning',
            name: firstName,
            date: 'Tuesday, 24 November'),
        const SizedBox(height: 16),
        const SectionLabel('My current order'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Linen two-piece suit',
                              style: theme.textTheme.titleMedium),
                          Text('Order #1042 • Made to measure',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    TagChip('Fitting', filled: false),
                  ],
                ),
                const SizedBox(height: 16),
                _progressSteps(context),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => OrderDetailScreen(
                              order: mockOrders.first)),
                    ),
                    child: const Text('View order details'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Your next fitting'),
        Card(
          child: ListTile(
            leading: const Icon(Icons.event_available_outlined),
            title: const Text('Today, 2:00-2:30 PM',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('With Amara • Needlefull Studio'),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SectionLabel('Balance to pay • #1042'),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Message'),
                    ),
                  ],
                ),
                Text('\$280.00', style: theme.textTheme.headlineMedium),
                Text('\$200 paid of \$480 total',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Your assigned tailor'),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Text('A')),
            title: const Text('Amara Okafor',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Senior tailor • Online'),
            trailing: FilledButton.tonal(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ChatScreen(
                      conversation: mockConversations.firstWhere(
                          (c) => c.name == 'Olivia Bennett')))),
              child: const Text('Chat with Amara'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.design_services_outlined),
                label: const Text('Book a service'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.straighten_outlined),
                label: const Text('Measurements'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Your orders, fittings, and tailor — all in one place.',
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _progressSteps(BuildContext context) {
    final theme = Theme.of(context);
    const steps = ['Received', 'Tailoring', 'Fitting', 'Ready'];
    const activeIndex = 2; // Fitting in progress
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Icon(
                  i < activeIndex
                      ? Icons.check_circle
                      : i == activeIndex
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                  size: 20,
                  color: i <= activeIndex
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                const SizedBox(height: 4),
                Text(steps[i],
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: i == activeIndex
                          ? FontWeight.w700
                          : FontWeight.w400,
                    )),
              ],
            ),
          ),
          if (i < steps.length - 1)
            Container(
              width: 16,
              height: 2,
              color: i < activeIndex
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
        ],
      ],
    );
  }
}
