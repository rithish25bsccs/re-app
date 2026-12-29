enum TaskStatus {
  notStarted('Not Started'),
  inProgress('In Progress'),
  underReview('Under Review'),
  completed('Completed'),
  blocked('Blocked');

  final String label;
  const TaskStatus(this.label);

  static TaskStatus fromString(String value) => TaskStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => TaskStatus.notStarted,
      );
}

enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High'),
  critical('Critical');

  final String label;
  const TaskPriority(this.label);

  static TaskPriority fromString(String value) => TaskPriority.values.firstWhere(
        (p) => p.name == value,
        orElse: () => TaskPriority.medium,
      );
}

class SiteTask {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final String category;
  final TaskStatus status;
  final TaskPriority priority;
  final int progressPercent;
  final String? assignedTo;
  final DateTime startDate;
  final DateTime dueDate;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SiteTask({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.priority,
    required this.progressPercent,
    this.assignedTo,
    required this.startDate,
    required this.dueDate,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  SiteTask copyWith({
    String? title,
    String? description,
    String? category,
    TaskStatus? status,
    TaskPriority? priority,
    int? progressPercent,
    String? assignedTo,
    DateTime? dueDate,
    DateTime? completedAt,
  }) {
    return SiteTask(
      id: id,
      projectId: projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      progressPercent: progressPercent ?? this.progressPercent,
      assignedTo: assignedTo ?? this.assignedTo,
      startDate: startDate,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'description': description,
        'category': category,
        'status': status.name,
        'priority': priority.name,
        'progressPercent': progressPercent,
        'assignedTo': assignedTo,
        'startDate': startDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SiteTask.fromJson(Map<String, dynamic> json) => SiteTask(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        category: (json['category'] as String?) ?? 'General',
        status: TaskStatus.fromString((json['status'] as String?) ?? 'notStarted'),
        priority: TaskPriority.fromString((json['priority'] as String?) ?? 'medium'),
        progressPercent: (json['progressPercent'] as int?) ?? 0,
        assignedTo: json['assignedTo'] as String?,
        startDate: DateTime.parse(json['startDate'] as String),
        dueDate: DateTime.parse(json['dueDate'] as String),
        completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

class Worker {
  final String id;
  final String projectId;
  final String name;
  final String phone;
  final String role;
  final String department;
  final bool isActive;
  final DateTime createdAt;

  const Worker({
    required this.id,
    required this.projectId,
    required this.name,
    required this.phone,
    required this.role,
    required this.department,
    this.isActive = true,
    required this.createdAt,
  });

  Worker copyWith({String? name, String? phone, String? role, String? department, bool? isActive}) => Worker(
        id: id,
        projectId: projectId,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        role: role ?? this.role,
        department: department ?? this.department,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'name': name,
        'phone': phone,
        'role': role,
        'department': department,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Worker.fromJson(Map<String, dynamic> json) => Worker(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        name: json['name'] as String,
        phone: (json['phone'] as String?) ?? '',
        role: (json['role'] as String?) ?? 'Worker',
        department: (json['department'] as String?) ?? 'General',
        isActive: (json['isActive'] as bool?) ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

enum AttendanceStatus {
  present('Present'),
  absent('Absent'),
  leave('Approved Leave');

  final String label;
  const AttendanceStatus(this.label);

  static AttendanceStatus fromString(String value) => AttendanceStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => AttendanceStatus.present,
      );
}

class AttendanceRecord {
  final String id;
  final String projectId;
  final String workerId;
  final String dateKey; // yyyy-MM-dd
  final AttendanceStatus status;
  final String? checkIn;
  final String? checkOut;

  const AttendanceRecord({
    required this.id,
    required this.projectId,
    required this.workerId,
    required this.dateKey,
    required this.status,
    this.checkIn,
    this.checkOut,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'workerId': workerId,
        'dateKey': dateKey,
        'status': status.name,
        'checkIn': checkIn,
        'checkOut': checkOut,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) => AttendanceRecord(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        workerId: json['workerId'] as String,
        dateKey: json['dateKey'] as String,
        status: AttendanceStatus.fromString((json['status'] as String?) ?? 'present'),
        checkIn: json['checkIn'] as String?,
        checkOut: json['checkOut'] as String?,
      );
}

class MaterialItem {
  final String id;
  final String projectId;
  final String name;
  final String category;
  final String unit;
  final double availableQuantity;
  final double minStockLevel;
  final String supplier;
  final DateTime updatedAt;

  const MaterialItem({
    required this.id,
    required this.projectId,
    required this.name,
    required this.category,
    required this.unit,
    required this.availableQuantity,
    required this.minStockLevel,
    required this.supplier,
    required this.updatedAt,
  });

  bool get isLowStock => availableQuantity <= minStockLevel;

  MaterialItem copyWith({double? availableQuantity, double? minStockLevel, String? supplier}) => MaterialItem(
        id: id,
        projectId: projectId,
        name: name,
        category: category,
        unit: unit,
        availableQuantity: availableQuantity ?? this.availableQuantity,
        minStockLevel: minStockLevel ?? this.minStockLevel,
        supplier: supplier ?? this.supplier,
        updatedAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'name': name,
        'category': category,
        'unit': unit,
        'availableQuantity': availableQuantity,
        'minStockLevel': minStockLevel,
        'supplier': supplier,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MaterialItem.fromJson(Map<String, dynamic> json) => MaterialItem(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        name: json['name'] as String,
        category: (json['category'] as String?) ?? 'General',
        unit: (json['unit'] as String?) ?? 'units',
        availableQuantity: (json['availableQuantity'] as num).toDouble(),
        minStockLevel: (json['minStockLevel'] as num).toDouble(),
        supplier: (json['supplier'] as String?) ?? '',
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

class MaterialUsage {
  final String id;
  final String projectId;
  final String materialId;
  final double quantityUsed;
  final String dateKey;
  final String description;
  final DateTime createdAt;

  const MaterialUsage({
    required this.id,
    required this.projectId,
    required this.materialId,
    required this.quantityUsed,
    required this.dateKey,
    required this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'materialId': materialId,
        'quantityUsed': quantityUsed,
        'dateKey': dateKey,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MaterialUsage.fromJson(Map<String, dynamic> json) => MaterialUsage(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        materialId: json['materialId'] as String,
        quantityUsed: (json['quantityUsed'] as num).toDouble(),
        dateKey: json['dateKey'] as String,
        description: (json['description'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
