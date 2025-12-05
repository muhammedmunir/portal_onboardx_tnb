import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:portal_onboardx/models/task_model.dart';
import 'package:portal_onboardx/models/document_model.dart';
import 'package:portal_onboardx/models/team_model.dart';

class ManagerService with ChangeNotifier {
  List<Task> _tasks = [];
  List<Document> _documents = [];
  List<Team> _teams = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  List<Document> get documents => _documents;
  List<Team> get teams => _teams;
  bool get isLoading => _isLoading;

  ManagerService() {
    _loadInitialData();
  }

  void _loadInitialData() {
    // Demo tasks
    _tasks = [
      Task(
        id: '1',
        title: 'Develop User Authentication System',
        description: 'Implement secure login and registration system with JWT tokens and password encryption.',
        teamId: 'team1',
        assignedTo: 'dev1',
        assignedToName: 'Ahmad Developer',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        dueDate: DateTime.now().add(const Duration(days: 7)),
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        checklist: [
          ChecklistItem(
            id: '1',
            description: 'Design database schema for users',
            isCompleted: true,
            completedAt: DateTime.now().subtract(const Duration(days: 1)),
          ),
          ChecklistItem(
            id: '2',
            description: 'Implement login API endpoint',
            isCompleted: true,
            completedAt: DateTime.now().subtract(const Duration(hours: 12)),
          ),
          ChecklistItem(
            id: '3',
            description: 'Create frontend login form with validation',
            isCompleted: false,
          ),
          ChecklistItem(
            id: '4',
            description: 'Add password reset functionality',
            isCompleted: false,
          ),
          ChecklistItem(
            id: '5',
            description: 'Write unit tests for authentication',
            isCompleted: false,
          ),
        ],
        attachments: ['auth_spec.pdf', 'api_docs.docx'],
      ),
      // ... other demo tasks
    ];

    // Demo documents
    _documents = [
      Document(
        id: '1',
        title: 'Project Requirements Document',
        description: 'Complete requirements specification for the new mobile application',
        fileUrl: '/documents/project_req.pdf',
        fileName: 'project_requirements_v2.pdf',
        fileType: 'pdf',
        fileSize: 2.5,
        uploadedBy: 'dev1',
        uploadedByName: 'Ahmad Developer',
        teamId: 'team1',
        uploadedAt: DateTime.now().subtract(const Duration(days: 5)),
        status: DocumentStatus.approved,
        reviewedBy: 'manager1',
        reviewedAt: DateTime.now().subtract(const Duration(days: 3)),
        reviewComments: 'Approved with minor suggestions for user flow improvements.',
      ),
      // ... other demo documents
    ];

    // Demo teams
    _teams = [
      Team(
        id: 'team1',
        name: 'Development Team',
        description: 'Software development and maintenance team responsible for mobile and web applications',
        managerId: 'manager1',
        managerName: 'Project Manager',
        managerEmail: 'manager@company.com',
        members: [
          TeamMember(
            id: 'dev1',
            name: 'Ahmad Developer',
            email: 'ahmad.dev@company.com',
            role: 'Senior Developer',
            joinedAt: DateTime.now().subtract(const Duration(days: 365)),
            isActive: true,
            assignedTasks: 5,
            completedTasks: 12,
          ),
          // ... other team members
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 400)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        activeTasks: 4,
        completedTasks: 25,
        status: TeamStatus.active,
      ),
    ];
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadDocuments() async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1) {
      // In real app, this would update the task object
      notifyListeners();
      await _saveData();
    }
  }

  Future<void> updateChecklistItem(String taskId, String itemId, bool isCompleted) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1) {
      // In real app, this would update the checklist item
      notifyListeners();
      await _saveData();
    }
  }

  Future<void> reviewDocument(String documentId, DocumentStatus status, String comments) async {
    final docIndex = _documents.indexWhere((doc) => doc.id == documentId);
    if (docIndex != -1) {
      // In real app, this would update the document
      notifyListeners();
      await _saveData();
    }
  }

  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  List<Task> getTasksByPriority(TaskPriority priority) {
    return _tasks.where((task) => task.priority == priority).toList();
  }

  List<Document> getDocumentsByStatus(DocumentStatus status) {
    return _documents.where((doc) => doc.status == status).toList();
  }

  int getPendingReviewsCount() {
    return _documents.where((doc) => doc.status == DocumentStatus.pending).length;
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final tasksJson = _tasks.map((task) => task.toJson()).toList();
      await prefs.setString('manager_tasks', jsonEncode(tasksJson));
      
      final docsJson = _documents.map((doc) => doc.toJson()).toList();
      await prefs.setString('manager_documents', jsonEncode(docsJson));
      
      final teamsJson = _teams.map((team) => team.toJson()).toList();
      await prefs.setString('manager_teams', jsonEncode(teamsJson));
    } catch (e) {
      if (kDebugMode) {
        print('Error saving manager data: $e');
      }
    }
  }

  Future<void> loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final tasksJson = prefs.getString('manager_tasks');
      if (tasksJson != null) {
        final tasksList = jsonDecode(tasksJson) as List;
        _tasks = tasksList.map((taskJson) => Task.fromJson(taskJson)).toList();
      }

      final docsJson = prefs.getString('manager_documents');
      if (docsJson != null) {
        final docsList = jsonDecode(docsJson) as List;
        _documents = docsList.map((docJson) => Document.fromJson(docJson)).toList();
      }

      final teamsJson = prefs.getString('manager_teams');
      if (teamsJson != null) {
        final teamsList = jsonDecode(teamsJson) as List;
        _teams = teamsList.map((teamJson) => Team.fromJson(teamJson)).toList();
      }

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading manager data: $e');
      }
    }
  }

  // Statistics methods
  int getTotalTasks() => _tasks.length;
  int getCompletedTasks() => _tasks.where((task) => task.status == TaskStatus.completed).length;
  int getOverdueTasks() => _tasks.where((task) => task.dueDate.isBefore(DateTime.now()) && task.status != TaskStatus.completed).length;
  double getCompletionRate() => _tasks.isEmpty ? 0 : (getCompletedTasks() / _tasks.length) * 100;

  int getTotalDocuments() => _documents.length;
  int getApprovedDocuments() => _documents.where((doc) => doc.status == DocumentStatus.approved).length;
  int getPendingDocuments() => _documents.where((doc) => doc.status == DocumentStatus.pending).length;
}