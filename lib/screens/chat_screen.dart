import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/ui_bits.dart';

/// Conversation detail (Figma: chat with Amara Okafor).
class ChatScreen extends StatefulWidget {
  final MockConversation conversation;

  const ChatScreen({super.key, required this.conversation});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.conversation;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.name, style: theme.textTheme.titleMedium),
            Text('Your assigned tailor • Online',
                style: theme.textTheme.labelSmall),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel('Your order • ${c.orderId}'),
                        Text('Linen two-piece suit',
                            style: theme.textTheme.titleSmall),
                        Text('Fitting scheduled • Today, 2:00 PM',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TagChip('Today, 24 Nov', filled: false),
                ),
                const SizedBox(height: 8),
                for (final m in mockChatMessages)
                  _bubble(context, m),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text('Your fitting is confirmed'),
                        Text('Today, 24 Nov • 2:00-2:30 PM',
                            style: theme.textTheme.bodySmall),
                        Text('Stitch Studio • With ${c.assignedTo}',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Only you and your shop can see this conversation.',
                    style: theme.textTheme.labelSmall,
                    textAlign: TextAlign.center),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24)),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primary,
                    child: IconButton(
                      icon: const Icon(Icons.send,
                          color: Colors.white, size: 18),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context, MockChatMessage m) {
    final theme = Theme.of(context);
    final alignRight = m.isCustomer;
    return Align(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: m.isSystem
              ? theme.colorScheme.surfaceContainerHighest
              : alignRight
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!alignRight && !m.isSystem)
              Text('${widget.conversation.assignedTo} • Your tailor',
                  style: theme.textTheme.labelSmall),
            Text(m.text),
            const SizedBox(height: 2),
            Text(m.time,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
