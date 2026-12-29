import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../widgets/app_cards.dart';
import '../../widgets/app_inputs.dart';
import '../../widgets/app_states.dart';

class GlobalSearchScreen extends StatefulWidget {
  final DatabaseService db;
  final AuthService auth;

  const GlobalSearchScreen({super.key, required this.db, required this.auth});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _ctrl = TextEditingController();
  String _category = 'All';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.auth.currentUser?.id ?? '';
    final allowedProjects = widget.db.projectsForUser(userId);
    final allowedIds = allowedProjects.map((p) => p.id).toSet();
    final q = _ctrl.text.trim().toLowerCase();

    final results = <Map<String, String>>[];

    if (_category == 'All' || _category == 'Projects') {
      for (final p in allowedProjects) {
        if (q.isEmpty || p.name.toLowerCase().contains(q) || p.location.toLowerCase().contains(q)) {
          results.add({'type': 'Project', 'title': p.name, 'sub': p.location});
        }
      }
    }
    if (_category == 'All' || _category == 'Tasks') {
      for (final t in widget.db.tasks.where((t) => allowedIds.contains(t.projectId))) {
        if (q.isEmpty || t.title.toLowerCase().contains(q)) {
          results.add({'type': 'Task', 'title': t.title, 'sub': '${t.status.label} • ${t.progressPercent}%'});
        }
      }
    }
    if (_category == 'All' || _category == 'Workforce') {
      for (final w in widget.db.workers.where((w) => allowedIds.contains(w.projectId))) {
        if (q.isEmpty || w.name.toLowerCase().contains(q) || w.role.toLowerCase().contains(q)) {
          results.add({'type': 'Worker', 'title': w.name, 'sub': '${w.role} • ${w.department}'});
        }
      }
    }
    if (_category == 'All' || _category == 'Materials') {
      for (final m in widget.db.materials.where((m) => allowedIds.contains(m.projectId))) {
        if (q.isEmpty || m.name.toLowerCase().contains(q)) {
          results.add({'type': 'Material', 'title': m.name, 'sub': '${m.availableQuantity} ${m.unit}'});
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Global Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppSearchField(
              controller: _ctrl,
              hint: 'Search projects, tasks, workers, materials...',
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() {}),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['All', 'Projects', 'Tasks', 'Workforce', 'Materials']
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    title: 'No matching records',
                    subtitle: 'Try a different keyword or filter.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final r = results[index];
                      return AppCard(
                        child: Row(
                          children: [
                            StatusBadge(label: r['type']!, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r['title']!, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text(r['sub']!, style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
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
