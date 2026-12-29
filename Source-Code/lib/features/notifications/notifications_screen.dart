import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_states.dart';

class NotificationsScreen extends StatefulWidget {
  final DatabaseService db;

  const NotificationsScreen({super.key, required this.db});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final list = widget.db.notifications;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (list.any((n) => !n.isRead))
            TextButton(
              onPressed: () async {
                for (var i = 0; i < list.length; i++) {
                  list[i] = list[i].copyWith(isRead: true);
                }
                await widget.db.persist();
                setState(() {});
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: list.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none,
              title: 'All caught up',
              subtitle: 'Notifications for tasks, low stock, and announcements will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final n = list[index];
                return AppCard(
                  onTap: () async {
                    list[index] = n.copyWith(isRead: true);
                    await widget.db.persist();
                    setState(() {});
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        n.isRead ? Icons.notifications_none : Icons.notifications_active,
                        color: n.isRead ? Colors.grey : Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(n.body),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('dd MMM, HH:mm').format(n.createdAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
