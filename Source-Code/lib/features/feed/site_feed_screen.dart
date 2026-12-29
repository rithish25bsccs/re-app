import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/social_models.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class SiteFeedScreen extends StatefulWidget {
  final DatabaseService? db;
  final AuthService? auth;

  const SiteFeedScreen({super.key, this.db, this.auth});

  @override
  State<SiteFeedScreen> createState() => _SiteFeedScreenState();
}

class _SiteFeedScreenState extends State<SiteFeedScreen> {
  Future<void> _publishPost() async {
    final db = widget.db;
    final user = widget.auth?.currentUser;
    if (db == null || user == null) return;

    final projects = db.projectsForUser(user.id);
    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a project first to publish site updates.')),
      );
      return;
    }

    String selectedProjectId = projects.first.id;
    final captionCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Publish Progress Update'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedProjectId,
                decoration: const InputDecoration(labelText: 'Project'),
                items: projects
                    .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedProjectId = v);
                },
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: captionCtrl,
                label: 'Progress Update',
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (captionCtrl.text.trim().isEmpty) return;
                final now = DateTime.now();
                db.posts.insert(
                  0,
                  ProgressPost(
                    id: 'pst_${now.millisecondsSinceEpoch}',
                    projectId: selectedProjectId,
                    authorName: user.name,
                    caption: captionCtrl.text.trim(),
                    photoUrls: const [],
                    createdAt: now,
                  ),
                );
                await db.persist();
                if (ctx.mounted) Navigator.pop(ctx);
                setState(() {});
              },
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addComment(ProgressPost post) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Comment'),
        content: AppTextField(controller: ctrl, label: 'Comment'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty || widget.db == null) return;
              final author = widget.auth?.currentUser?.name ?? 'User';
              final idx = widget.db!.posts.indexWhere((p) => p.id == post.id);
              if (idx != -1) {
                widget.db!.posts[idx] = post.copyWith(
                  comments: [...post.comments, '$author: ${ctrl.text.trim()}'],
                );
                await widget.db!.persist();
              }
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = widget.db;
    if (db == null) return const Scaffold(body: LoadingState());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Site Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Publish Update',
            onPressed: _publishPost,
          ),
        ],
      ),
      body: db.posts.isEmpty
          ? EmptyState(
              icon: Icons.dynamic_feed_outlined,
              title: 'No site updates yet',
              subtitle: 'Share daily construction progress updates with your project team.',
              action: FilledButton.icon(
                onPressed: _publishPost,
                icon: const Icon(Icons.add),
                label: const Text('Publish Update'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: db.posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final post = db.posts[index];
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            child: Text(post.authorName.isNotEmpty ? post.authorName[0] : 'S'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  DateFormat('dd MMM yyyy, HH:mm').format(post.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(post.caption),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              final idx = db.posts.indexWhere((p) => p.id == post.id);
                              if (idx != -1) {
                                db.posts[idx] = post.copyWith(likes: post.likes + 1);
                                await db.persist();
                                setState(() {});
                              }
                            },
                            icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
                            label: Text('${post.likes}'),
                          ),
                          TextButton.icon(
                            onPressed: () => _addComment(post),
                            icon: const Icon(Icons.comment_outlined, size: 18),
                            label: Text('${post.comments.length}'),
                          ),
                        ],
                      ),
                      if (post.comments.isNotEmpty) ...[
                        const Divider(),
                        ...post.comments.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(c, style: Theme.of(context).textTheme.bodySmall),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}
