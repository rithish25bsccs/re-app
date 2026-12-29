import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/social_models.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class TeamChatScreen extends StatefulWidget {
  final DatabaseService? db;
  final AuthService? auth;

  const TeamChatScreen({super.key, this.db, this.auth});

  @override
  State<TeamChatScreen> createState() => _TeamChatScreenState();
}

class _TeamChatScreenState extends State<TeamChatScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String channelId) async {
    final db = widget.db;
    final user = widget.auth?.currentUser;
    if (db == null || user == null || _msgCtrl.text.trim().isEmpty) return;

    final now = DateTime.now();
    db.messages.add(
      ChatMessage(
        id: 'msg_${now.millisecondsSinceEpoch}',
        channelId: channelId,
        senderId: user.id,
        senderName: user.name,
        text: _msgCtrl.text.trim(),
        createdAt: now,
      ),
    );
    _msgCtrl.clear();
    await db.persist();
    setState(() {});
  }

  Future<void> _createAnnouncement() async {
    final db = widget.db;
    final user = widget.auth?.currentUser;
    if (db == null || user == null) return;

    final projects = db.projectsForUser(user.id);
    if (projects.isEmpty) return;

    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final canPostOfficial = user.role == UserRole.admin ||
        user.role == UserRole.manager ||
        user.role == UserRole.supervisor;
    bool isOfficial = canPostOfficial;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Announcement / Discussion'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(controller: titleCtrl, label: 'Title'),
              const SizedBox(height: 10),
              AppTextField(controller: bodyCtrl, label: 'Message', maxLines: 3),
              if (canPostOfficial)
                SwitchListTile(
                  title: const Text('Official Announcement'),
                  value: isOfficial,
                  onChanged: (v) => setDialogState(() => isOfficial = v),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
                final now = DateTime.now();
                db.announcements.insert(
                  0,
                  Announcement(
                    id: 'ann_${now.millisecondsSinceEpoch}',
                    projectId: projects.first.id,
                    title: titleCtrl.text.trim(),
                    body: bodyCtrl.text.trim(),
                    authorName: user.name,
                    isOfficial: isOfficial,
                    createdAt: now,
                  ),
                );
                db.addNotification(
                  isOfficial ? 'Official Announcement' : 'New Discussion',
                  titleCtrl.text.trim(),
                  category: 'announcement',
                );
                await db.persist();
                if (ctx.mounted) Navigator.pop(ctx);
                setState(() {});
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = widget.db;
    final user = widget.auth?.currentUser;
    if (db == null || user == null) return const Scaffold(body: LoadingState());

    const channelId = 'general_site_chat';
    final chatMessages = db.messages.where((m) => m.channelId == channelId).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Team & Community'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Team Chat'),
              Tab(text: 'Announcements'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Expanded(
                  child: chatMessages.isEmpty
                      ? const EmptyState(
                          icon: Icons.chat_bubble_outline,
                          title: 'No messages yet',
                          subtitle: 'Start a conversation with your construction team.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: chatMessages.length,
                          itemBuilder: (context, index) {
                            final m = chatMessages[index];
                            final isMe = m.senderId == user.id;
                            return Align(
                              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                constraints: const BoxConstraints(maxWidth: 300),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? Theme.of(context).colorScheme.primaryContainer
                                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (!isMe)
                                      Text(
                                        m.senderName,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                      ),
                                    Text(m.text),
                                    const SizedBox(height: 2),
                                    Text(
                                      DateFormat('HH:mm').format(m.createdAt),
                                      style: Theme.of(context).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          decoration: const InputDecoration(hintText: 'Type a message...'),
                          onSubmitted: (_) => _sendMessage(channelId),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _sendMessage(channelId),
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Scaffold(
              floatingActionButton: FloatingActionButton(
                onPressed: _createAnnouncement,
                child: const Icon(Icons.campaign_outlined),
              ),
              body: db.announcements.isEmpty
                  ? const EmptyState(
                      icon: Icons.campaign_outlined,
                      title: 'No announcements',
                      subtitle: 'Tap + to post an official announcement or discussion.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: db.announcements.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final a = db.announcements[index];
                        return AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      a.title,
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: a.isOfficial ? 'Official' : 'Discussion',
                                    color: a.isOfficial ? AppColors.primary : AppColors.info,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(a.body),
                              const SizedBox(height: 6),
                              Text(
                                '${a.authorName} • ${DateFormat('dd MMM, HH:mm').format(a.createdAt)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
