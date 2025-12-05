class Team {
  final String id;
  final String name;
  final String description;
  final String managerId;
  final String managerName;
  final String managerEmail;
  final List<TeamMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int activeTasks;
  final int completedTasks;
  final TeamStatus status;

  Team({
    required this.id,
    required this.name,
    required this.description,
    required this.managerId,
    required this.managerName,
    required this.managerEmail,
    required this.members,
    required this.createdAt,
    required this.updatedAt,
    required this.activeTasks,
    required this.completedTasks,
    required this.status,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      managerId: json['managerId'] ?? '',
      managerName: json['managerName'] ?? '',
      managerEmail: json['managerEmail'] ?? '',
      members: (json['members'] as List? ?? [])
          .map((member) => TeamMember.fromJson(member))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toString()),
      activeTasks: json['activeTasks'] ?? 0,
      completedTasks: json['completedTasks'] ?? 0,
      status: TeamStatus.values.firstWhere(
        (e) => e.toString() == 'TeamStatus.${json['status']}',
        orElse: () => TeamStatus.active,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'managerId': managerId,
      'managerName': managerName,
      'managerEmail': managerEmail,
      'members': members.map((member) => member.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'activeTasks': activeTasks,
      'completedTasks': completedTasks,
      'status': status.toString().split('.').last,
    };
  }
}

class TeamMember {
  final String id;
  final String name;
  final String email;
  final String role;
  final DateTime joinedAt;
  final bool isActive;
  final int assignedTasks;
  final int completedTasks;

  TeamMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.joinedAt,
    required this.isActive,
    required this.assignedTasks,
    required this.completedTasks,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'member',
      joinedAt: DateTime.parse(json['joinedAt'] ?? DateTime.now().toString()),
      isActive: json['isActive'] ?? true,
      assignedTasks: json['assignedTasks'] ?? 0,
      completedTasks: json['completedTasks'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'joinedAt': joinedAt.toIso8601String(),
      'isActive': isActive,
      'assignedTasks': assignedTasks,
      'completedTasks': completedTasks,
    };
  }
}

class TeamPerformance {
  final String teamId;
  final String teamName;
  final int totalTasks;
  final int completedTasks;
  final int overdueTasks;
  final double completionRate;
  final double averageCompletionTime; // in hours
  final DateTime periodStart;
  final DateTime periodEnd;

  TeamPerformance({
    required this.teamId,
    required this.teamName,
    required this.totalTasks,
    required this.completedTasks,
    required this.overdueTasks,
    required this.completionRate,
    required this.averageCompletionTime,
    required this.periodStart,
    required this.periodEnd,
  });

  factory TeamPerformance.fromJson(Map<String, dynamic> json) {
    return TeamPerformance(
      teamId: json['teamId'] ?? '',
      teamName: json['teamName'] ?? '',
      totalTasks: json['totalTasks'] ?? 0,
      completedTasks: json['completedTasks'] ?? 0,
      overdueTasks: json['overdueTasks'] ?? 0,
      completionRate: (json['completionRate'] ?? 0).toDouble(),
      averageCompletionTime: (json['averageCompletionTime'] ?? 0).toDouble(),
      periodStart: DateTime.parse(json['periodStart'] ?? DateTime.now().toString()),
      periodEnd: DateTime.parse(json['periodEnd'] ?? DateTime.now().toString()),
    );
  }
}

enum TeamStatus {
  active,
  inactive,
  archived,
}