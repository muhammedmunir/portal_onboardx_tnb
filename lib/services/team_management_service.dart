import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class TeamManagementService with ChangeNotifier {
  List<dynamic> _teams = [];
  bool _isLoading = false;

  List<dynamic> get teams => _teams;
  bool get isLoading => _isLoading;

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

  TeamManagementService() {
    loadTeams();
  }

  Future<void> loadTeams() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(Uri.parse('$backendBaseUrl/teams'));
      if (response.statusCode == 200) {
        _teams = jsonDecode(response.body) as List<dynamic>;
      } else {
        if (kDebugMode) {
          print(
            'Failed to load teams: ${response.statusCode} ${response.body}',
          );
        }
        _teams = [];
      }
    } catch (e) {
      if (kDebugMode) print('Error loading teams: $e');
      _teams = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTeam(Map<String, dynamic> teamData) async {
    try {
      final response = await http.post(
        Uri.parse('$backendBaseUrl/teams'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(teamData),
      );

      if (response.statusCode == 200) {
        await loadTeams();
        return true;
      } else {
        if (kDebugMode) {
          print(
            'Failed to create team: ${response.statusCode} ${response.body}',
          );
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('Error creating team: $e');
      return false;
    }
  }

  Future<bool> updateTeam(String noTeam, Map<String, dynamic> teamData) async {
    try {
      final response = await http.put(
        Uri.parse('$backendBaseUrl/teams/$noTeam'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(teamData),
      );

      if (response.statusCode == 200) {
        await loadTeams();
        return true;
      } else {
        if (kDebugMode) {
          print(
            'Failed to update team: ${response.statusCode} ${response.body}',
          );
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('Error updating team: $e');
      return false;
    }
  }

  /// Modified: return detailed result map so UI can show message
  Future<Map<String, dynamic>> deleteTeam(String noTeam) async {
    try {
      final response = await http.delete(
        Uri.parse('$backendBaseUrl/teams/$noTeam'),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // refresh
        await loadTeams();
        return {
          'success': true,
          'status': response.statusCode,
          'message': response.statusCode == 204
              ? 'Deleted (no content)'
              : (jsonDecode(response.body)['message'] ?? 'Deleted'),
        };
      } else {
        String body = response.body;
        String msg = 'Failed to delete team';
        try {
          final parsed = jsonDecode(body);
          if (parsed is Map && parsed['error'] != null)
            msg = parsed['error'].toString();
          else if (parsed is Map && parsed['message'] != null)
            msg = parsed['message'].toString();
          else
            msg = body;
        } catch (_) {
          msg = body.isNotEmpty ? body : 'Status ${response.statusCode}';
        }

        if (kDebugMode)
          print('Failed to delete team: ${response.statusCode} $body');
        return {
          'success': false,
          'status': response.statusCode,
          'message': msg,
        };
      }
    } catch (e) {
      if (kDebugMode) print('Error deleting team: $e');
      return {'success': false, 'status': 0, 'message': e.toString()};
    }
  }
}
