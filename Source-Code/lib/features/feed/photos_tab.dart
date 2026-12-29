import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/project_models.dart';
import '../../models/social_models.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class PhotosTab extends StatefulWidget {
  final Project project;
  final DatabaseService db;
  final AuthService auth;

  const PhotosTab({super.key, required this.project, required this.db, required this.auth});

  @override
  State<PhotosTab> createState() => _PhotosTabState();
}

class _PhotosTabState extends State<PhotosTab> {
  Future<void> _addPhotoDialog() async {
    final captionCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Foundation');
    final urlCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Site Photo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(controller: captionCtrl, label: 'Caption / Description'),
            const SizedBox(height: 10),
            AppTextField(controller: catCtrl, label: 'Activity Category'),
            const SizedBox(height: 10),
            AppTextField(controller: urlCtrl, label: 'Image URL or Reference (optional)'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (captionCtrl.text.trim().isEmpty) return;
              final now = DateTime.now();
              widget.db.photos.insert(
                0,
                SitePhoto(
                  id: 'pho_${now.millisecondsSinceEpoch}',
                  projectId: widget.project.id,
                  caption: captionCtrl.text.trim(),
                  activityCategory: catCtrl.text.trim().isEmpty ? 'General' : catCtrl.text.trim(),
                  imageUrl: urlCtrl.text.trim(),
                  uploadedBy: widget.auth.currentUser?.name ?? 'Supervisor',
                  createdAt: now,
                ),
              );
              await widget.db.persist();
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.db.photos.where((p) => p.projectId == widget.project.id).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addPhotoDialog,
        child: const Icon(Icons.add_a_photo_outlined),
      ),
      body: photos.isEmpty
          ? const EmptyState(
              icon: Icons.photo_library_outlined,
              title: 'No site photos yet',
              subtitle: 'Tap + to add construction progress photos.',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.sizeOf(context).width >= 720 ? 3 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                final p = photos[index];
                return AppCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.image_outlined, size: 40),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${p.activityCategory} • ${DateFormat('dd MMM').format(p.createdAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
