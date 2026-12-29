import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sitesupervisor/models/operations_models.dart';
import 'package:sitesupervisor/models/project_models.dart';
import 'package:sitesupervisor/models/user_profile.dart';
import 'package:sitesupervisor/services/auth_service.dart';
import 'package:sitesupervisor/services/database_service.dart';
import 'package:sitesupervisor/services/sync_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AuthService registers, prevents duplicates, and logs out', () async {
    final auth = AuthService();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final err1 = await auth.register(
      name: 'Rithish',
      email: 'rithish@example.com',
      phone: '9999999999',
      password: 'password123',
      role: UserRole.supervisor,
    );
    expect(err1, isNull);
    expect(auth.isAuthenticated, isTrue);

    final err2 = await auth.register(
      name: 'Duplicate',
      email: 'rithish@example.com',
      phone: '9999999999',
      password: 'password123',
      role: UserRole.member,
    );
    expect(err2, isNotNull);

    await auth.logout();
    expect(auth.isAuthenticated, isFalse);
  });

  test('DatabaseService scopes projects to authorized users', () {
    final db = DatabaseService();
    final now = DateTime.now();
    db.projects.addAll([
      Project(
        id: 'p1',
        name: 'Tower A',
        description: '',
        location: 'Chennai',
        startDate: now,
        expectedEndDate: now.add(const Duration(days: 90)),
        status: ProjectStatus.active,
        memberIds: const ['u1'],
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
      ),
      Project(
        id: 'p2',
        name: 'Tower B',
        description: '',
        location: 'Coimbatore',
        startDate: now,
        expectedEndDate: now.add(const Duration(days: 90)),
        status: ProjectStatus.active,
        memberIds: const ['u2'],
        createdBy: 'u2',
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    expect(db.projectsForUser('u1').map((p) => p.id), ['p1']);
    expect(db.projectsForUser('u2').map((p) => p.id), ['p2']);
  });

  test('MaterialItem detects low stock accurately', () {
    final item = MaterialItem(
      id: 'm1',
      projectId: 'p1',
      name: 'OPC Cement',
      category: 'Cement',
      unit: 'bags',
      availableQuantity: 8,
      minStockLevel: 10,
      supplier: 'ABC',
      updatedAt: DateTime.now(),
    );
    expect(item.isLowStock, isTrue);
  });

  test('SyncService queues offline changes and clears on sync', () async {
    final sync = SyncService();
    sync.setOnline(false);
    sync.queueChange();
    sync.queueChange();
    expect(sync.pendingChanges, 2);

    sync.setOnline(true);
    expect(sync.pendingChanges, 0);
    expect(sync.lastSyncedAt, isNotNull);
  });
}
