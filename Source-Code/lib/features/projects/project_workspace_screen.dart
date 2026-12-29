import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/project_models.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../tasks/tasks_tab.dart';
import '../workforce/workforce_tab.dart';
import '../materials/materials_tab.dart';
import '../feed/photos_tab.dart';

class ProjectWorkspaceScreen extends StatelessWidget {
  final Project project;
  final DatabaseService db;
  final AuthService auth;

  const ProjectWorkspaceScreen({
    super.key,
    required this.project,
    required this.db,
    required this.auth,
  });

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMM yyyy');
    final projectTasks = db.tasks.where((t) => t.projectId == project.id).toList();
    final projectWorkers = db.workers.where((w) => w.projectId == project.id && w.isActive).toList();
    final projectMaterials = db.materials.where((m) => m.projectId == project.id).toList();
    final projectPhotos = db.photos.where((p) => p.projectId == project.id).toList();

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(project.name),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Tasks'),
              Tab(text: 'Workforce'),
              Tab(text: 'Materials'),
              Tab(text: 'Photos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              project.name,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          StatusBadge(label: project.status.label, color: Theme.of(context).colorScheme.primary),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(project.description.isEmpty ? 'No description provided.' : project.description),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16),
                          const SizedBox(width: 6),
                          Text(project.location.isEmpty ? 'Location not set' : project.location),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Timeline: ${df.format(project.startDate)} → ${df.format(project.expectedEndDate)}'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Tasks',
                        value: '${projectTasks.length}',
                        icon: Icons.task_alt,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Workforce',
                        value: '${projectWorkers.length}',
                        icon: Icons.groups,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Materials',
                        value: '${projectMaterials.length}',
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Site Photos',
                        value: '${projectPhotos.length}',
                        icon: Icons.photo_library_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            TasksTab(project: project, db: db),
            WorkforceTab(project: project, db: db),
            MaterialsTab(project: project, db: db),
            PhotosTab(project: project, db: db, auth: auth),
          ],
        ),
      ),
    );
  }
}
