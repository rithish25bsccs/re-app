import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/operations_models.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';

class AnalyticsScreen extends StatelessWidget {
  final DatabaseService db;
  final AuthService auth;

  const AnalyticsScreen({super.key, required this.db, required this.auth});

  @override
  Widget build(BuildContext context) {
    final userId = auth.currentUser?.id ?? '';
    final allowedIds = db.projectsForUser(userId).map((p) => p.id).toSet();

    final tasks = db.tasks.where((t) => allowedIds.contains(t.projectId)).toList();
    final completed = tasks.where((t) => t.status == TaskStatus.completed).length;
    final overdue = tasks
        .where((t) => t.status != TaskStatus.completed && t.dueDate.isBefore(DateTime.now()))
        .length;
    final completionRate = tasks.isEmpty ? 0 : ((completed / tasks.length) * 100).round();

    final lowStock = db.materials.where((m) => allowedIds.contains(m.projectId) && m.isLowStock).length;
    final presentTotal = db.attendance
        .where((a) => allowedIds.contains(a.projectId) && a.status == AttendanceStatus.present)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Project Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Overall Task Completion', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: tasks.isEmpty ? 0 : completed / tasks.length),
                const SizedBox(height: 6),
                Text('$completionRate% ($completed of ${tasks.length} tasks completed)'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.3,
            children: [
              StatCard(
                label: 'Overdue Tasks',
                value: '$overdue',
                icon: Icons.schedule,
                color: AppColors.error,
              ),
              StatCard(
                label: 'Low Stock Items',
                value: '$lowStock',
                icon: Icons.inventory_2_outlined,
                color: AppColors.warning,
              ),
              StatCard(
                label: 'Total Present Logs',
                value: '$presentTotal',
                icon: Icons.groups,
                color: AppColors.success,
              ),
              StatCard(
                label: 'Daily Reports',
                value: '${db.reports.where((r) => allowedIds.contains(r.projectId)).length}',
                icon: Icons.description_outlined,
                color: AppColors.info,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
