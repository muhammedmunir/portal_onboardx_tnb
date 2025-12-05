class Document {
  final String id;
  final String title;
  final String description;
  final String fileUrl;
  final String fileName;
  final String fileType;
  final double fileSize;
  final String uploadedBy;
  final String uploadedByName;
  final String teamId;
  final DateTime uploadedAt;
  final DocumentStatus status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewComments;

  Document({
    required this.id,
    required this.title,
    required this.description,
    required this.fileUrl,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.uploadedBy,
    required this.uploadedByName,
    required this.teamId,
    required this.uploadedAt,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewComments,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      fileUrl: json['fileUrl'] ?? '',
      fileName: json['fileName'] ?? '',
      fileType: json['fileType'] ?? '',
      fileSize: (json['fileSize'] ?? 0).toDouble(),
      uploadedBy: json['uploadedBy'] ?? '',
      uploadedByName: json['uploadedByName'] ?? '',
      teamId: json['teamId'] ?? '',
      uploadedAt: DateTime.parse(json['uploadedAt'] ?? DateTime.now().toString()),
      status: DocumentStatus.values.firstWhere(
        (e) => e.toString() == 'DocumentStatus.${json['status']}',
        orElse: () => DocumentStatus.pending,
      ),
      reviewedBy: json['reviewedBy'],
      reviewedAt: json['reviewedAt'] != null ? DateTime.parse(json['reviewedAt']) : null,
      reviewComments: json['reviewComments'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'fileType': fileType,
      'fileSize': fileSize,
      'uploadedBy': uploadedBy,
      'uploadedByName': uploadedByName,
      'teamId': teamId,
      'uploadedAt': uploadedAt.toIso8601String(),
      'status': status.toString().split('.').last,
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt?.toIso8601String(),
      'reviewComments': reviewComments,
    };
  }
}

enum DocumentStatus {
  pending,
  approved,
  rejected,
  underReview,
}