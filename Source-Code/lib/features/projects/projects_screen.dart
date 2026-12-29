import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/project_models.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';
import 'project_workspace_screen.dart';

class ProjectsScreen extends StatefulWidget {
  final DatabaseService? db;
  final AuthService? auth;

  const ProjectsScreen({super.key, this.db, this.auth});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _searchCtrl = TextEditingController();
  ProjectStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showProjectDialog({Project? existing}) async {
    final db = widget.db;
    final user = widget.auth?.currentUser;
    if (db == null || user == null) return;

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final locCtrl = TextEditingController(text: existing?.location ?? '');
    ProjectStatus status = existing?.status ?? ProjectStatus.active;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'New Construction Project' : 'Edit Project'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(controller: nameCtrl, label: 'Project Name'),
                const SizedBox(height: 10),
                AppTextField(controller: locCtrl, label: 'Location'),
                const SizedBox(height: 10),
                AppTextField(controller: descCtrl, label: 'Description', maxLines: 3),
                const SizedBox(height: 10),
                DropdownButtonFormField<ProjectStatus>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ProjectStatus.values
                      .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => status = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final now = DateTime.now();
                if (existing == null) {
                  db.projects.insert(
                    0,
                    Project(
                      id: 'prj_${now.millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      location: locCtrl.text.trim(),
                      startDate: now,
                      expectedEndDate: now.add(const Duration(days: 180)),
                      status: status,
                      memberIds: [user.id],
                      createdBy: user.id,
                      createdAt: now,
                      updatedAt: now,
                    ),
                  );
                } else {
                  final idx = db.projects.indexWhere((p) => p.id == existing.id);
                  if (idx != -1) {
                    db.projects[idx] = existing.copyWith(
                      name: nameCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      location: locCtrl.text.trim(),
                      status: status,
                    );
                  }
                }
                await db.persist();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Create' : 'Save'),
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
    if (db == null || user == null) {
      return const Scaffold(body: LoadingState());
    }

    final query = _searchCtrl.text.trim().toLowerCase();
    final projects = db.projectsForUser(user.id).where((p) {
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.location.toLowerCase().contains(query);
      final matchesStatus = _statusFilter == null || p.status == _statusFilter;
      return matchesQuery && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'New Project',
            onPressed: () => _showProjectDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AppSearchField(
              controller: _searchCtrl,
              hint: 'Search projects by name or location...',
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() {}),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _statusFilter == null,
                  onSelected: (_) => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                ...ProjectStatus.values.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(s.label),
                      selected: _statusFilter == s,
                      onSelected: (_) => setState(() => _statusFilter = s),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: projects.isEmpty
                ? EmptyState(
                    icon: Icons.apartment_outlined,
                    title: 'No projects found',
                    subtitle: 'Create a construction project to start managing tasks, workforce, and reports.',
                    action: PrimaryButton(
                      label: 'Create Project',
                      fullWidth: false,
                      icon: Icons.add,
                      onPressed: () => _showProjectDialog(),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: projects.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final p = projects[index];
                      return AppCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProjectWorkspaceScreen(
                              project: p,
                              db: db,
                              auth: widget.auth!,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.name,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                StatusBadge(
                                  label: p.status.label,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(p.location.isEmpty ? 'Location not specified' : p.location),
                            const SizedBox(height: 4),
                            Text(
                              'Due ${DateFormat('dd MMM yyyy').format(p.expectedEndDate)}',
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
    );
  }
}
