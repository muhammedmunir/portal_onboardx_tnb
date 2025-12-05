class ChatMessage {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final MessageType type;
  final String? attachmentUrl;
  final String? attachmentName;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    required this.type,
    this.attachmentUrl,
    this.attachmentName,
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      chatId: json['chatId'] ?? '',
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? '',
      message: json['message'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toString()),
      type: MessageType.values.firstWhere(
        (e) => e.toString() == 'MessageType.${json['type']}',
        orElse: () => MessageType.text,
      ),
      attachmentUrl: json['attachmentUrl'],
      attachmentName: json['attachmentName'],
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'type': type.toString().split('.').last,
      'attachmentUrl': attachmentUrl,
      'attachmentName': attachmentName,
      'isRead': isRead,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? senderName,
    String? message,
    DateTime? timestamp,
    MessageType? type,
    String? attachmentUrl,
    String? attachmentName,
    bool? isRead,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentName: attachmentName ?? this.attachmentName,
      isRead: isRead ?? this.isRead,
    );
  }
}

class ChatSession {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String department;
  final ChatStatus status;
  final DateTime createdAt;
  final DateTime lastMessageAt;
  final int unreadCount;
  final List<ChatMessage> messages;
  final String? assignedAgent;
  final String? assignedAgentName;

  ChatSession({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.department,
    required this.status,
    required this.createdAt,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.messages,
    this.assignedAgent,
    this.assignedAgentName,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userEmail: json['userEmail'] ?? '',
      department: json['department'] ?? '',
      status: ChatStatus.values.firstWhere(
        (e) => e.toString() == 'ChatStatus.${json['status']}',
        orElse: () => ChatStatus.active,
      ),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      lastMessageAt: DateTime.parse(json['lastMessageAt'] ?? DateTime.now().toString()),
      unreadCount: json['unreadCount'] ?? 0,
      messages: (json['messages'] as List? ?? [])
          .map((msg) => ChatMessage.fromJson(msg))
          .toList(),
      assignedAgent: json['assignedAgent'],
      assignedAgentName: json['assignedAgentName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'department': department,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'lastMessageAt': lastMessageAt.toIso8601String(),
      'unreadCount': unreadCount,
      'messages': messages.map((msg) => msg.toJson()).toList(),
      'assignedAgent': assignedAgent,
      'assignedAgentName': assignedAgentName,
    };
  }

  ChatSession copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    String? department,
    ChatStatus? status,
    DateTime? createdAt,
    DateTime? lastMessageAt,
    int? unreadCount,
    List<ChatMessage>? messages,
    String? assignedAgent,
    String? assignedAgentName,
  }) {
    return ChatSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      department: department ?? this.department,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      messages: messages ?? this.messages,
      assignedAgent: assignedAgent ?? this.assignedAgent,
      assignedAgentName: assignedAgentName ?? this.assignedAgentName,
    );
  }
}

class SupportDepartment {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String color;
  final bool isOnline;
  final String operatingHours;
  final String currentWaitTime;
  final List<String> activeAgents;
  final int activeChats;

  SupportDepartment({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.isOnline,
    required this.operatingHours,
    required this.currentWaitTime,
    required this.activeAgents,
    required this.activeChats,
  });

  factory SupportDepartment.fromJson(Map<String, dynamic> json) {
    return SupportDepartment(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? 'help',
      color: json['color'] ?? '#107966',
      isOnline: json['isOnline'] ?? false,
      operatingHours: json['operatingHours'] ?? '',
      currentWaitTime: json['currentWaitTime'] ?? '',
      activeAgents: List<String>.from(json['activeAgents'] ?? []),
      activeChats: json['activeChats'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'color': color,
      'isOnline': isOnline,
      'operatingHours': operatingHours,
      'currentWaitTime': currentWaitTime,
      'activeAgents': activeAgents,
      'activeChats': activeChats,
    };
  }
}

enum MessageType {
  text,
  image,
  file,
  system,
}

enum ChatStatus {
  active,
  waiting,
  resolved,
  closed,
}