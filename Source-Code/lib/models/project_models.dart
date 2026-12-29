enum ProjectStatus {
  planning('Planning'),
  active('Active'),
  onHold('On Hold'),
  completed('Completed');

  final String label;
  const ProjectStatus(this.label);

  static ProjectStatus fromString(String value) => ProjectStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => ProjectStatus.active,
      );
}

class Project {
  final String id;
  final String name;
  final String description;
  final String location;
  final DateTime startDate;
  final DateTime expectedEndDate;
  final ProjectStatus status;
  final List<String> memberIds;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.startDate,
    required this.expectedEndDate,
    required this.status,
    required this.memberIds,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  Project copyWith({
    String? name,
    String? description,
    String? location,
    DateTime? startDate,
    DateTime? expectedEndDate,
    ProjectStatus? status,
    List<String>? memberIds,
    DateTime? updatedAt,
  }) {
    return Project(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      expectedEndDate: expectedEndDate ?? this.expectedEndDate,
      status: status ?? this.status,
      memberIds: memberIds ?? this.memberIds,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'location': location,
        'startDate': startDate.toIso8601String(),
        'expectedEndDate': expectedEndDate.toIso8601String(),
        'status': status.name,
        'memberIds': memberIds,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        name: json['name'] as String,
        description: (json['description'] as String?) ?? '',
        location: (json['location'] as String?) ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        expectedEndDate: DateTime.parse(json['expectedEndDate'] as String),
        status: ProjectStatus.fromString((json['status'] as String?) ?? 'active'),
        memberIds: List<String>.from((json['memberIds'] as List?) ?? const []),
        createdBy: (json['createdBy'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
