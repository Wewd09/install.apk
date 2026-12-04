import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';

/// Team tab (Figma: Your team).
class AdminTeamTab extends StatelessWidget {
  const AdminTeamTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onShift = mockTeam.where((m) => m.onShift).length;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Your team', style: theme.textTheme.titleLarge),
              Text('Good work starts with a great team.',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: StatCard(
                          value: '${mockTeam.length}',
                          label: 'Team members')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: StatCard(
                          value: '0$onShift', label: 'On shift today')),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search team members',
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
                      label: const Text('All staff'),
                      selected: true,
                      onSelected: (_) {}),
                  ActionChip(
                      label: const Text('On shift'), onPressed: () {}),
                  ActionChip(
                      label: const Text('Off duty'), onPressed: () {}),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    for (final m in mockTeam)
                      ListTile(
                        leading: CircleAvatar(
                          child: Text(m.name.isNotEmpty ? m.name[0] : '?'),
                        ),
                        title: Text(m.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text('${m.role} • ${m.workload}'),
                        trailing: TagChip(
                            m.onShift ? 'On shift' : 'Off duty',
                            filled: m.onShift),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: const Text('Manage roles & permissions'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
