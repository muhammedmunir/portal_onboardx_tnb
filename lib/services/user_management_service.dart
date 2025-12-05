import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class UserManagementService with ChangeNotifier {
  List<dynamic> _managers = [];
  List<dynamic> _platformUsers = [];
  bool _isLoading = false;

  List<dynamic> _teams = [];

  List<dynamic> get managers => _managers;
  List<dynamic> get platformUsers => _platformUsers;
  bool get isLoading => _isLoading;
  List<dynamic> get teams => _teams;

  String get backendBaseUrl {
    if (kIsWeb) {
      try {
        return "http://172.26.177.227:8000/api";
      } catch (e) {
        return "http://localhost:8000/api";
      }
    } else {
      if (Platform.isAndroid) {
        return "http://10.0.2.2:8000/api";
      } else {
        return "http://localhost:8000/api";
      }
    }
  }

  UserManagementService() {
    loadUsers();
    fetchTeams();
  }

  Future<void> loadUsers() async {
    try {
      _isLoading = true;
      notifyListeners();

      final managerResponse = await http.get(Uri.parse('$backendBaseUrl/manager'));
      final userResponse = await http.get(Uri.parse('$backendBaseUrl/users'));

      if (managerResponse.statusCode == 200) {
        _managers = jsonDecode(managerResponse.body) as List<dynamic>;
      } else {
        _managers = [];
      }

      if (userResponse.statusCode == 200) {
        _platformUsers = jsonDecode(userResponse.body) as List<dynamic>;
      } else {
        _platformUsers = [];
      }
    } catch (e) {
      if (kDebugMode) print('Error loading users: $e');
      _managers = [];
      _platformUsers = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Teams
  Future<void> fetchTeams() async {
    try {
      final resp = await http.get(Uri.parse('$backendBaseUrl/teams'));
      if (resp.statusCode == 200) {
        _teams = jsonDecode(resp.body) as List<dynamic>;
      } else {
        _teams = [];
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching teams: $e');
      _teams = [];
      notifyListeners();
    }
  }

  // Manager Methods
  Future<bool> createManager(Map<String, dynamic> managerData) async {
    try {
      final response = await http.post(
        Uri.parse('$backendBaseUrl/manager'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(managerData),
      );

      if (response.statusCode == 200) {
        await loadUsers();
        return true;
      } else {
        if (kDebugMode) {
          print('Create manager failed: ${response.statusCode} ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('Error creating manager: $e');
      return false;
    }
  }

  Future<bool> updateManager(
    String id,
    Map<String, dynamic> managerData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$backendBaseUrl/manager/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(managerData),
      );

      if (response.statusCode == 200) {
        await loadUsers();
        return true;
      } else {
        if (kDebugMode) print('Update manager failed: ${response.body}');
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('Error updating manager: $e');
      return false;
    }
  }

  Future<bool> deleteManager(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$backendBaseUrl/manager/$id'),
      );

      if (response.statusCode == 200) {
        await loadUsers();
        return true;
      } else {
        if (kDebugMode) print('Delete manager failed: ${response.body}');
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('Error deleting manager: $e');
      return false;
    }
  }

  // Platform User Methods
  Future<bool> updatePlatformUser(
    String id,
    Map<String, dynamic> userData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$backendBaseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200) {
        await loadUsers();
        return true;
      } else {
        if (kDebugMode) print('Update platform user failed: ${response.body}');
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('Error updating platform user: $e');
      return false;
    }
  }

  Future<bool> deletePlatformUser(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$backendBaseUrl/users/$id'),
      );

      if (response.statusCode == 200) {
        await loadUsers();
        return true;
      } else {
        if (kDebugMode) print('Delete platform user failed: ${response.body}');
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('Error deleting platform user: $e');
      return false;
    }
  }
}