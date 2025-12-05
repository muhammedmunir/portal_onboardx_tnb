import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ParkingManagementService with ChangeNotifier {
  List<dynamic> _parkingSpots = [];
  bool _isLoading = false;

  List<dynamic> get parkingSpots => _parkingSpots;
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

  ParkingManagementService() {
    loadParkingSpots();
  }

  Future<void> loadParkingSpots() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(Uri.parse('$backendBaseUrl/parking'));
      if (response.statusCode == 200) {
        _parkingSpots = jsonDecode(response.body) as List<dynamic>;
      } else {
        if (kDebugMode) {
          print('Failed to load parking spots: ${response.statusCode}');
        }
        _parkingSpots = [];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading parking spots: $e');
      }
      _parkingSpots = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createParkingSpot(Map<String, dynamic> parkingData) async {
    try {
      final response = await http.post(
        Uri.parse('$backendBaseUrl/parking'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(parkingData),
      );

      if (response.statusCode == 200) {
        await loadParkingSpots();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to create parking spot: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating parking spot: $e');
      }
      return false;
    }
  }

  Future<bool> updateParkingSpot(
    String id,
    Map<String, dynamic> parkingData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$backendBaseUrl/parking/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(parkingData),
      );

      if (response.statusCode == 200) {
        await loadParkingSpots();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to update parking spot: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating parking spot: $e');
      }
      return false;
    }
  }

  Future<bool> deleteParkingSpot(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$backendBaseUrl/parking/$id'),
      );

      if (response.statusCode == 200) {
        await loadParkingSpots();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to delete parking spot: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting parking spot: $e');
      }
      return false;
    }
  }

  // Existing method for getting parking by office and type
  Future<List<dynamic>> getParkingByOfficeAndType(
    String officeId,
    String type,
  ) async {
    try {
      final resp = await http.get(
        Uri.parse('$backendBaseUrl/parking/$officeId/$type'),
      );

      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as List<dynamic>;
      } else {
        print(
          'ParkingService.getParkingByOfficeAndType status ${resp.statusCode}',
        );
        return [];
      }
    } catch (e) {
      print('ParkingService.getParkingByOfficeAndType error: $e');
      return [];
    }
  }
}
