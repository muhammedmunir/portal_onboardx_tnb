import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class OfficeManagementService with ChangeNotifier {
  List<dynamic> _offices = [];
  bool _isLoading = false;

  List<dynamic> get offices => _offices;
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

  OfficeManagementService() {
    loadOffices();
  }

  Future<void> loadOffices() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(Uri.parse('$backendBaseUrl/office'));
      if (response.statusCode == 200) {
        _offices = jsonDecode(response.body) as List<dynamic>;
      } else {
        if (kDebugMode) {
          print('Failed to load offices: ${response.statusCode}');
        }
        _offices = [];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading offices: $e');
      }
      _offices = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createOffice(Map<String, dynamic> officeData) async {
    try {
      final response = await http.post(
        Uri.parse('$backendBaseUrl/office'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(officeData),
      );

      if (response.statusCode == 200) {
        await loadOffices();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to create office: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating office: $e');
      }
      return false;
    }
  }

  Future<bool> updateOffice(String id, Map<String, dynamic> officeData) async {
    try {
      final response = await http.put(
        Uri.parse('$backendBaseUrl/office/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(officeData),
      );

      if (response.statusCode == 200) {
        await loadOffices();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to update office: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating office: $e');
      }
      return false;
    }
  }

  Future<bool> deleteOffice(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$backendBaseUrl/office/$id'),
      );

      if (response.statusCode == 200) {
        await loadOffices();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to delete office: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting office: $e');
      }
      return false;
    }
  }
}
