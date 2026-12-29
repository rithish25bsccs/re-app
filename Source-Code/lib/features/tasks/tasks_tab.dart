import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/operations_models.dart';
import '../../models/project_models.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class TasksTab extends StatefulWidget {
  final Project project;
  final DatabaseService db;

  const TasksTab({super.key, required this.project, required this.db});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  final _searchCtrl = TextEditingController();
  TaskStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return AppColors.success;
      case TaskStatus.inProgress:
        return AppColors.info;
      case TaskStatus.underReview:
        return AppColors.warning;
      case TaskStatus.blocked:
        return AppColors.error;
      case TaskStatus.notStarted:
        return Colors.grey;
    }
  }

  Future<void> _showTaskDialog({SiteTask? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Structural');
    final assigneeCtrl = TextEditingController(text: existing?.assignedTo ?? '');
    TaskStatus status = existing?.status ?? TaskStatus.notStarted;
    TaskPriority priority = existing?.priority ?? TaskPriority.medium;
    double progress = (existing?.progressPercent ?? 0).toDouble();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'New Task' : 'Update Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(controller: titleCtrl, label: 'Task Title'),
                const SizedBox(height: 10),
                AppTextField(controller: catCtrl, label: 'Category (e.g. Structural, Electrical)'),
                const SizedBox(height: 10),
                AppTextField(controller: assigneeCtrl, label: 'Assigned To'),
                const SizedBox(height: 10),
                AppTextField(controller: descCtrl, label: 'Description', maxLines: 2),
                const SizedBox(height: 10),
                DropdownButtonFormField<TaskStatus>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: TaskStatus.values
                      .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() {
                        status = v;
                        if (v == TaskStatus.completed) progress = 100;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<TaskPriority>(
                  value: priority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: TaskPriority.values
                      .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => priority = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Progress'),
                    Text('${progress.round()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Slider(
                  value: progress,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  onChanged: (v) => setDialogState(() {
                    progress = v;
                    if (v == 100) status = TaskStatus.completed;
                  }),
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () async {
                  widget.db.tasks.removeWhere((t) => t.id == existing.id);
                  await widget.db.persist();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Delete', style: TextStyle(color: AppColors.error)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final now = DateTime.now();
                final pct = progress.round().clamp(0, 100);
                if (existing == null) {
                  widget.db.tasks.insert(
                    0,
                    SiteTask(
                      id: 'tsk_${now.millisecondsSinceEpoch}',
                      projectId: widget.project.id,
                      title: titleCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      category: catCtrl.text.trim().isEmpty ? 'General' : catCtrl.text.trim(),
                      status: status,
                      priority: priority,
                      progressPercent: pct,
                      assignedTo: assigneeCtrl.text.trim().isEmpty ? null : assigneeCtrl.text.trim(),
                      startDate: now,
                      dueDate: now.add(const Duration(days: 7)),
                      completedAt: status == TaskStatus.completed ? now : null,
                      createdAt: now,
                      updatedAt: now,
                    ),
                  );
                  widget.db.addNotification(
                    'New Task Assigned',
                    '${titleCtrl.text.trim()} in ${widget.project.name}',
                    category: 'task',
                  );
                } else {
                  final idx = widget.db.tasks.indexWhere((t) => t.id == existing.id);
                  if (idx != -1) {
                    widget.db.tasks[idx] = existing.copyWith(
                      title: titleCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      category: catCtrl.text.trim(),
                      status: status,
                      priority: priority,
                      progressPercent: pct,
                      assignedTo: assigneeCtrl.text.trim().isEmpty ? null : assigneeCtrl.text.trim(),
                      completedAt: status == TaskStatus.completed ? now : null,
                    );
                  }
                }
                await widget.db.persist();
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
    final allTasks = widget.db.tasks.where((t) => t.projectId == widget.project.id).toList();
    final avgProgress = allTasks.isEmpty
        ? 0.0
        : allTasks.map((t) => t.progressPercent).reduce((a, b) => a + b) / allTasks.length;

    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = allTasks.where((t) {
      final matchesQ = query.isEmpty || t.title.toLowerCase().contains(query);
      final matchesS = _statusFilter == null || t.status == _statusFilter;
      return matchesQ && matchesS;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Overall Task Progress', style: TextStyle(fontWeight: FontWeight.w700)),
                      Text('${avgProgress.round()}%'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: avgProgress / 100),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppSearchField(
              controller: _searchCtrl,
              hint: 'Search tasks...',
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() {}),
            ),
          ),
          const SizedBox(height: 8),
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
                ...TaskStatus.values.map(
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
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.task_alt,
                    title: 'No tasks yet',
                    subtitle: 'Tap + to add a construction task.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final t = filtered[index];
                      return AppCard(
                        onTap: () => _showTaskDialog(existing: t),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.title,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                  ),
                                ),
                                StatusBadge(label: t.status.label, color: _statusColor(t.status)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('${t.category} • Priority: ${t.priority.label}'),
                            if (t.assignedTo != null) Text('Assigned: ${t.assignedTo}'),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(child: LinearProgressIndicator(value: t.progressPercent / 100)),
                                const SizedBox(width: 10),
                                Text('${t.progressPercent}%'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Due ${DateFormat('dd MMM yyyy').format(t.dueDate)}',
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
