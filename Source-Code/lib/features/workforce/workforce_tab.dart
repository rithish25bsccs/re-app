import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/operations_models.dart';
import '../../models/project_models.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class WorkforceTab extends StatefulWidget {
  final Project project;
  final DatabaseService db;

  const WorkforceTab({super.key, required this.project, required this.db});

  @override
  State<WorkforceTab> createState() => _WorkforceTabState();
}

class _WorkforceTabState extends State<WorkforceTab> {
  final _searchCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String get _dateKey => DateFormat('yyyy-MM-dd').format(_selectedDate);

  Future<void> _showWorkerDialog({Worker? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final roleCtrl = TextEditingController(text: existing?.role ?? 'Mason');
    final deptCtrl = TextEditingController(text: existing?.department ?? 'Civil');
    bool isActive = existing?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Worker' : 'Edit Worker'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(controller: nameCtrl, label: 'Full Name'),
                const SizedBox(height: 10),
                AppTextField(
                  controller: phoneCtrl,
                  label: 'Phone',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                AppTextField(controller: roleCtrl, label: 'Job Role'),
                const SizedBox(height: 10),
                AppTextField(controller: deptCtrl, label: 'Department'),
                if (existing != null)
                  SwitchListTile(
                    title: const Text('Active'),
                    value: isActive,
                    onChanged: (v) => setDialogState(() => isActive = v),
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
                  widget.db.workers.add(
                    Worker(
                      id: 'wrk_${now.millisecondsSinceEpoch}',
                      projectId: widget.project.id,
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      role: roleCtrl.text.trim().isEmpty ? 'Worker' : roleCtrl.text.trim(),
                      department: deptCtrl.text.trim().isEmpty ? 'General' : deptCtrl.text.trim(),
                      createdAt: now,
                    ),
                  );
                } else {
                  final idx = widget.db.workers.indexWhere((w) => w.id == existing.id);
                  if (idx != -1) {
                    widget.db.workers[idx] = existing.copyWith(
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      role: roleCtrl.text.trim(),
                      department: deptCtrl.text.trim(),
                      isActive: isActive,
                    );
                  }
                }
                await widget.db.persist();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markAttendance(Worker worker, AttendanceStatus status) async {
    final idx = widget.db.attendance.indexWhere(
      (a) =>
          a.projectId == widget.project.id &&
          a.workerId == worker.id &&
          a.dateKey == _dateKey,
    );
    final nowTime = DateFormat('HH:mm').format(DateTime.now());
    final record = AttendanceRecord(
      id: idx == -1
          ? 'att_${DateTime.now().millisecondsSinceEpoch}_${worker.id}'
          : widget.db.attendance[idx].id,
      projectId: widget.project.id,
      workerId: worker.id,
      dateKey: _dateKey,
      status: status,
      checkIn: status == AttendanceStatus.present ? nowTime : null,
    );
    if (idx == -1) {
      widget.db.attendance.add(record);
    } else {
      widget.db.attendance[idx] = record;
    }
    await widget.db.persist();
    setState(() {});
  }

  AttendanceStatus? _statusFor(String workerId) {
    final match = widget.db.attendance.where(
      (a) =>
          a.projectId == widget.project.id &&
          a.workerId == workerId &&
          a.dateKey == _dateKey,
    );
    return match.isEmpty ? null : match.first.status;
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final workers = widget.db.workers
        .where((w) =>
            w.projectId == widget.project.id &&
            (query.isEmpty || w.name.toLowerCase().contains(query) || w.role.toLowerCase().contains(query)))
        .toList();

    final dayRecords = widget.db.attendance
        .where((a) => a.projectId == widget.project.id && a.dateKey == _dateKey)
        .toList();
    final presentCount = dayRecords.where((a) => a.status == AttendanceStatus.present).length;
    final absentCount = dayRecords.where((a) => a.status == AttendanceStatus.absent).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showWorkerDialog(),
        child: const Icon(Icons.person_add_alt_1),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Attendance: ${DateFormat('dd MMM yyyy').format(_selectedDate)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text('Present: $presentCount  •  Absent: $absentCount'),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppSearchField(
              controller: _searchCtrl,
              hint: 'Search workforce...',
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() {}),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: workers.isEmpty
                ? const EmptyState(
                    icon: Icons.groups_outlined,
                    title: 'No workforce members',
                    subtitle: 'Tap + to add workers to this project.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: workers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final w = workers[index];
                      final currentStatus = _statusFor(w.id);
                      return AppCard(
                        onTap: () => _showWorkerDialog(existing: w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    w.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                  ),
                                ),
                                StatusBadge(
                                  label: w.isActive ? 'Active' : 'Inactive',
                                  color: w.isActive ? AppColors.success : Colors.grey,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${w.role} • ${w.department}'),
                            if (w.phone.isNotEmpty) Text(w.phone),
                            if (w.isActive) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                children: AttendanceStatus.values.map((st) {
                                  final selected = currentStatus == st;
                                  return ChoiceChip(
                                    label: Text(st.label),
                                    selected: selected,
                                    onSelected: (_) => _markAttendance(w, st),
                                  );
                                }).toList(),
                              ),
                            ],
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
