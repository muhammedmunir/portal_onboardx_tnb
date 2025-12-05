class User {
  final String id;
  final String email;
  final String name;
  final String role; // 'admin', 'manager', 'support'
  final String? department; // Only for support role
  final String? teamId; // Only for manager role
  final bool isOnline;
  final DateTime lastActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.department,
    this.teamId,
    required this.isOnline,
    required this.lastActive,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? 'support',
      department: json['department'],
      teamId: json['teamId'],
      isOnline: json['isOnline'] ?? false,
      lastActive: DateTime.parse(json['lastActive'] ?? DateTime.now().toString()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'department': department,
      'teamId': teamId,
      'isOnline': isOnline,
      'lastActive': lastActive.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
