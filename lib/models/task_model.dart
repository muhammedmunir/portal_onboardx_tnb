class Task {
  final String id;
  final String title;
  final String description;
  final String teamId;
  final String assignedTo;
  final String assignedToName;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime dueDate;
  final DateTime createdAt;
  final List<ChecklistItem> checklist;
  final List<String> attachments;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.teamId,
    required this.assignedTo,
    required this.assignedToName,
    required this.status,
    required this.priority,
    required this.dueDate,
    required this.createdAt,
    required this.checklist,
    required this.attachments,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      teamId: json['teamId'] ?? '',
      assignedTo: json['assignedTo'] ?? '',
      assignedToName: json['assignedToName'] ?? '',
      status: TaskStatus.values.firstWhere(
        (e) => e.toString() == 'TaskStatus.${json['status']}',
        orElse: () => TaskStatus.pending,
      ),
      priority: TaskPriority.values.firstWhere(
        (e) => e.toString() == 'TaskPriority.${json['priority']}',
        orElse: () => TaskPriority.medium,
      ),
      dueDate: DateTime.parse(json['dueDate'] ?? DateTime.now().toString()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      checklist: (json['checklist'] as List? ?? [])
          .map((item) => ChecklistItem.fromJson(item))
          .toList(),
      attachments: List<String>.from(json['attachments'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'teamId': teamId,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'status': status.toString().split('.').last,
      'priority': priority.toString().split('.').last,
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'checklist': checklist.map((item) => item.toJson()).toList(),
      'attachments': attachments,
    };
  }
}

class ChecklistItem {
  final String id;
  final String description;
  final bool isCompleted;
  final DateTime? completedAt;

  ChecklistItem({
    required this.id,
    required this.description,
    required this.isCompleted,
    this.completedAt,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
    };
  }
}

enum TaskStatus {
  pending,
  inProgress,
  completed,
  cancelled,
}

enum TaskPriority {
  low,
  medium,
  high,
  urgent,
}