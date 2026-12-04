import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';

/// Schedule tab (Figma: My schedule).
class EmployeeScheduleTab extends StatelessWidget {
  const EmployeeScheduleTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const dates = ['23', '24', '25', '26', '27', '28', '29'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('My schedule', style: theme.textTheme.titleLarge),
        Text('Your shifts, fittings & due dates',
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('November 2026', style: theme.textTheme.titleSmall),
            TextButton(onPressed: () {}, child: const Text('Today')),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < 7; i++)
                  Column(
                    children: [
                      Text(days[i],
                          style: theme.textTheme.labelSmall),
                      const SizedBox(height: 4),
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: i == 1
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        child: Text(
                          dates[i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: i == 1
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SectionLabel('My shift today'),
            TagChip('On shift', filled: true),
          ],
        ),
        Card(
          child: ListTile(
            title: const Text('9:00 AM - 6:00 PM',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Shop floor • Break 1:00-1:30 PM'),
            trailing: Text('Tue, 24 Nov', style: theme.textTheme.labelSmall),
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel("Today's agenda"),
        Card(
          child: Column(
            children: [
              for (final a in mockAgenda)
                ListTile(
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: a.isBreak
                        ? theme.colorScheme.surfaceContainerHighest
                        : theme.colorScheme.primaryContainer,
                    child: Text(a.time,
                        style: const TextStyle(fontSize: 10)),
                  ),
                  title: Text(a.title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: a.isBreak
                              ? theme.colorScheme.onSurfaceVariant
                              : null)),
                  subtitle: Text(a.subtitle),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('Only your shift and assigned work are shown.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center),
      ],
    );
  }
}
