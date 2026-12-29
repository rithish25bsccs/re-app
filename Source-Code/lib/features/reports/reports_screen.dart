import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/operations_models.dart';
import '../../models/social_models.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../services/pdf_report_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class ReportsScreen extends StatefulWidget {
  final DatabaseService? db;
  final AuthService? auth;

  const ReportsScreen({super.key, this.db, this.auth});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Future<void> _generateReportDialog() async {
    final db = widget.db;
    final user = widget.auth?.currentUser;
    if (db == null || user == null) return;

    final projects = db.projectsForUser(user.id);
    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a project first to generate a report.')),
      );
      return;
    }

    String projectId = projects.first.id;
    DateTime reportDate = DateTime.now();
    final issuesCtrl = TextEditingController();
    final remarksCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final dateKey = DateFormat('yyyy-MM-dd').format(reportDate);
          final pTasks = db.tasks.where((t) => t.projectId == projectId).toList();
          final completed = pTasks.where((t) => t.status == TaskStatus.completed).length;
          final ongoing = pTasks.where((t) => t.status == TaskStatus.inProgress).length;
          final pending = pTasks.where((t) => t.status == TaskStatus.notStarted).length;
          final present = db.attendance
              .where((a) =>
                  a.projectId == projectId &&
                  a.dateKey == dateKey &&
                  a.status == AttendanceStatus.present)
              .length;
          final usages = db.materialUsages
              .where((u) => u.projectId == projectId && u.dateKey == dateKey)
              .toList();
          final matSummary = usages.isEmpty
              ? 'Not recorded'
              : usages.map((u) => '${u.quantityUsed} units (${u.description})').join(', ');

          return AlertDialog(
            title: const Text('Generate Daily Report'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: projectId,
                    decoration: const InputDecoration(labelText: 'Project'),
                    items: projects
                        .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => projectId = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Date: $dateKey'),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: reportDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) setDialogState(() => reportDate = picked);
                        },
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const Divider(),
                  Text('Tasks: $completed done, $ongoing ongoing, $pending pending'),
                  Text('Present Workers: $present'),
                  Text('Materials: $matSummary'),
                  const SizedBox(height: 10),
                  AppTextField(controller: issuesCtrl, label: 'Issues & Delays', maxLines: 2),
                  const SizedBox(height: 10),
                  AppTextField(controller: remarksCtrl, label: 'Supervisor Remarks', maxLines: 2),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              FilledButton(
                onPressed: () async {
                  final duplicate = db.reports.any(
                    (r) => r.projectId == projectId && r.dateKey == dateKey,
                  );
                  if (duplicate) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('A report for this project and date already exists.')),
                    );
                    return;
                  }
                  final now = DateTime.now();
                  db.reports.insert(
                    0,
                    DailyReport(
                      id: 'rep_${now.millisecondsSinceEpoch}',
                      projectId: projectId,
                      dateKey: dateKey,
                      supervisorName: user.name,
                      completedTasksCount: completed,
                      ongoingTasksCount: ongoing,
                      pendingTasksCount: pending,
                      presentWorkersCount: present,
                      materialsSummary: matSummary,
                      issuesAndDelays: issuesCtrl.text.trim().isEmpty
                          ? 'None recorded'
                          : issuesCtrl.text.trim(),
                      remarks: remarksCtrl.text.trim(),
                      createdAt: now,
                    ),
                  );
                  db.addNotification(
                    'Daily Report Generated',
                    'Report for $dateKey is ready.',
                    category: 'report',
                  );
                  await db.persist();
                  if (ctx.mounted) Navigator.pop(ctx);
                  setState(() {});
                },
                child: const Text('Save Report'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = widget.db;
    if (db == null) return const Scaffold(body: LoadingState());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_outlined),
            tooltip: 'Generate Report',
            onPressed: _generateReportDialog,
          ),
        ],
      ),
      body: db.reports.isEmpty
          ? EmptyState(
              icon: Icons.description_outlined,
              title: 'No daily reports yet',
              subtitle: 'Generate an automated daily progress report from your project data.',
              action: FilledButton.icon(
                onPressed: _generateReportDialog,
                icon: const Icon(Icons.add),
                label: const Text('Generate Report'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: db.reports.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final r = db.reports[index];
                final project = db.projects.firstWhere(
                  (p) => p.id == r.projectId,
                  orElse: () => db.projects.first,
                );
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${project.name} • ${r.dateKey}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          IconButton(
                            icon: const Icon(Icons.picture_as_pdf_outlined),
                            tooltip: 'Export PDF',
                            onPressed: () => PdfReportService.exportDailyReport(
                              project: project,
                              report: r,
                            ),
                          ),
                        ],
                      ),
                      Text('Supervisor: ${r.supervisorName}'),
                      Text('Tasks: ${r.completedTasksCount} done, ${r.ongoingTasksCount} ongoing'),
                      Text('Present Workers: ${r.presentWorkersCount}'),
                      Text('Materials: ${r.materialsSummary}'),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
