import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/operations_models.dart';
import '../../models/project_models.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_states.dart';
import '../notifications/notifications_screen.dart';
import '../search/global_search_screen.dart';
import '../analytics/analytics_screen.dart';

class DashboardScreen extends StatefulWidget {
  final DatabaseService? db;
  final AuthService? auth;

  const DashboardScreen({super.key, this.db, this.auth});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? _selectedProjectId;

  @override
  Widget build(BuildContext context) {
    final db = widget.db;
    final user = widget.auth?.currentUser;
    if (db == null || user == null) {
      return const Scaffold(body: LoadingState());
    }

    final projects = db.projectsForUser(user.id);
    if (projects.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('SiteSupervisor')),
        body: const EmptyState(
          icon: Icons.engineering_outlined,
          title: 'Welcome to SiteSupervisor',
          subtitle: 'Create your first construction project in the Projects tab to see live site metrics here.',
        ),
      );
    }

    final activeProjects = projects.where((p) => p.status == ProjectStatus.active).length;
    final scopedTasks = _selectedProjectId == null
        ? db.tasks
        : db.tasks.where((t) => t.projectId == _selectedProjectId).toList();
    final completedTasks = scopedTasks.where((t) => t.status == TaskStatus.completed).length;
    final pendingTasks = scopedTasks.where((t) => t.status != TaskStatus.completed).length;

    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final presentToday = db.attendance
        .where((a) =>
            a.dateKey == todayKey &&
            a.status == AttendanceStatus.present &&
            (_selectedProjectId == null || a.projectId == _selectedProjectId))
        .length;

    final lowStockCount = db.materials
        .where((m) =>
            m.isLowStock &&
            (_selectedProjectId == null || m.projectId == _selectedProjectId))
        .length;

    final unreadNotifications = db.notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SiteSupervisor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Global Search',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GlobalSearchScreen(db: db, auth: widget.auth!),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'Analytics',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AnalyticsScreen(db: db, auth: widget.auth!),
              ),
            ),
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => NotificationsScreen(db: db)),
                  );
                },
              ),
              if (unreadNotifications > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String?>(
            value: _selectedProjectId,
            decoration: const InputDecoration(
              labelText: 'Filter by Project',
              prefixIcon: Icon(Icons.apartment_outlined, size: 20),
            ),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('All Assigned Projects')),
              ...projects.map(
                (p) => DropdownMenuItem<String?>(value: p.id, child: Text(p.name)),
              ),
            ],
            onChanged: (v) => setState(() => _selectedProjectId = v),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: MediaQuery.sizeOf(context).width >= 720 ? 4 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.2,
            children: [
              StatCard(
                label: 'Active Projects',
                value: '$activeProjects',
                icon: Icons.apartment,
                color: AppColors.primary,
              ),
              StatCard(
                label: 'Completed Tasks',
                value: '$completedTasks',
                icon: Icons.check_circle_outline,
                color: AppColors.success,
              ),
              StatCard(
                label: 'Pending Tasks',
                value: '$pendingTasks',
                icon: Icons.pending_actions,
                color: AppColors.warning,
              ),
              StatCard(
                label: 'Present Today',
                value: '$presentToday',
                icon: Icons.groups_outlined,
                color: AppColors.info,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (lowStockCount > 0)
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$lowStockCount material(s) are at or below minimum stock level.',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Recent Announcements',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (db.announcements.isEmpty)
            const AppCard(child: Text('No project announcements yet.'))
          else
            ...db.announcements.take(3).map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(a.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
