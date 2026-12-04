import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import 'chat_screen.dart';

/// Conversations list (Figma: Messages tab).
class MessagesScreen extends StatelessWidget {
  final String heading;
  final String subtitle;

  const MessagesScreen({
    super.key,
    required this.heading,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(heading, style: theme.textTheme.titleLarge),
              Text(subtitle, style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search customer or order',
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
                      label: const Text('All conversations'),
                      selected: true,
                      onSelected: (_) {}),
                  ActionChip(
                      label: const Text('Unread 3'), onPressed: () {}),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: mockConversations.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final c = mockConversations[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  child: Text(c.name.isNotEmpty ? c.name[0] : '?'),
                ),
                title: Row(
                  children: [
                    Expanded(
                        child: Text(c.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600))),
                    Text(c.time,
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: Colors.grey)),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.preview,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('Assigned: ${c.assignedTo} • ${c.orderId}',
                        style: theme.textTheme.labelSmall),
                  ],
                ),
                trailing: c.unread > 0
                    ? CircleAvatar(
                        radius: 10,
                        backgroundColor: theme.colorScheme.primary,
                        child: Text('${c.unread}',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.white)),
                      )
                    : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => ChatScreen(conversation: c)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
