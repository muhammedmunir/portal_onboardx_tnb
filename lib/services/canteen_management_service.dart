import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CanteenManagementService with ChangeNotifier {
  List<dynamic> _canteens = [];
  bool _isLoading = false;

  List<dynamic> get canteens => _canteens;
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

  CanteenManagementService() {
    loadCanteens();
  }

  Future<void> loadCanteens() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(Uri.parse('$backendBaseUrl/canteen'));
      if (response.statusCode == 200) {
        _canteens = jsonDecode(response.body) as List<dynamic>;
      } else {
        if (kDebugMode) {
          print('Failed to load canteens: ${response.statusCode}');
        }
        _canteens = [];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading canteens: $e');
      }
      _canteens = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCanteen(Map<String, dynamic> canteenData) async {
    try {
      final response = await http.post(
        Uri.parse('$backendBaseUrl/canteen'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(canteenData),
      );

      if (response.statusCode == 200) {
        await loadCanteens();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to create canteen: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating canteen: $e');
      }
      return false;
    }
  }

  Future<bool> updateCanteen(
    String id,
    Map<String, dynamic> canteenData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$backendBaseUrl/canteen/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(canteenData),
      );

      if (response.statusCode == 200) {
        await loadCanteens();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to update canteen: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating canteen: $e');
      }
      return false;
    }
  }

  Future<bool> deleteCanteen(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$backendBaseUrl/canteen/$id'),
      );

      if (response.statusCode == 200) {
        await loadCanteens();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to delete canteen: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting canteen: $e');
      }
      return false;
    }
  }

  // Existing method for getting canteens by office
  Future<List<Map<String, dynamic>>> getCanteensByOffice(
    String officeId,
  ) async {
    try {
      final resp = await http.get(
        Uri.parse('$backendBaseUrl/canteen/office/$officeId'),
      );
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as List<dynamic>;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        print('CanteenService.getCanteensByOffice failed: ${resp.statusCode}');
        return [];
      }
    } catch (e) {
      print('CanteenService.getCanteensByOffice error: $e');
      return [];
    }
  }
}
