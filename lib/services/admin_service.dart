import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:portal_onboardx/models/team_model.dart' as team_model;
import 'dart:io' show Platform;

class AdminService with ChangeNotifier {
  bool _isLoading = false;
  Map<String, dynamic> _stats = {};

  bool get isLoading => _isLoading;
  Map<String, dynamic> get stats => _stats;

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

  AdminService() {
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      _isLoading = true;
      notifyListeners();

      final usersResponse = await http.get(Uri.parse('$backendBaseUrl/users'));
      final teamsResponse = await http.get(Uri.parse('$backendBaseUrl/teams'));
      final officesResponse = await http.get(
        Uri.parse('$backendBaseUrl/office'),
      );
      final parkingResponse = await http.get(
        Uri.parse('$backendBaseUrl/parking'),
      );
      final canteenResponse = await http.get(
        Uri.parse('$backendBaseUrl/canteen'),
      );
      final learningsResponse = await http.get(
        Uri.parse('$backendBaseUrl/learnings'),
      );
      final managerResponse = await http.get(
        Uri.parse('$backendBaseUrl/manager'),
      );
      final supportResponse = await http.get(
        Uri.parse('$backendBaseUrl/support'),
      );
      final departmentResponse = await http.get(
        Uri.parse('$backendBaseUrl/department'),
      );

      _stats = {
        'totalUsers': usersResponse.statusCode == 200
            ? (jsonDecode(usersResponse.body) as List).length
            : 0,
        'totalManagers': managerResponse.statusCode == 200
            ? (jsonDecode(managerResponse.body) as List).length
            : 0,
        'totalSupports': supportResponse.statusCode == 200
            ? (jsonDecode(supportResponse.body) as List).length
            : 0,
        'totalTeams': teamsResponse.statusCode == 200
            ? (jsonDecode(teamsResponse.body) as List).length
            : 0,
        'totalOffices': officesResponse.statusCode == 200
            ? (jsonDecode(officesResponse.body) as List).length
            : 0,
        'totalParking': parkingResponse.statusCode == 200
            ? (jsonDecode(parkingResponse.body) as List).length
            : 0,
        'totalCanteens': canteenResponse.statusCode == 200
            ? (jsonDecode(canteenResponse.body) as List).length
            : 0,
        'totalLearnings': learningsResponse.statusCode == 200
            ? (jsonDecode(learningsResponse.body) as List).length
            : 0,
        'totalDepartments': departmentResponse.statusCode == 200
            ? (jsonDecode(departmentResponse.body) as List).length
            : 0,
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error loading stats: $e');
      }
      _stats = {
        'totalUsers': 0,
        'totalManagers': 0,
        'totalSupports': 0,
        'totalTeams': 0,
        'totalOffices': 0,
        'totalParking': 0,
        'totalCanteens': 0,
        'totalLearnings': 0,
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshStats() async {
    await _loadStats();
  }
}
