import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

class AuthManagerService {
  final fb.FirebaseAuth _firebaseAuth = fb.FirebaseAuth.instance;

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

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final user = await _signInWithEmail(email, password);
      if (user != null) {
        return {
          'success': true,
          'user': {
            'uid': user.uid,
            'email': user.email,
            'displayName': user.displayName,
          },
          'role': 'manager',
        };
      }
      return {'success': false, 'error': 'Login failed'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<fb.User?> _signInWithEmail(String email, String password) async {
    try {
      fb.UserCredential userCredential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      await _syncManagerProfile(userCredential.user!);
      return userCredential.user;
    } catch (e) {
      print("Error signing in as manager: $e");
      rethrow;
    }
  }

  Future<bool> _syncManagerProfile(fb.User firebaseUser) async {
    try {
      final idToken = await firebaseUser.getIdToken(true);
      final payload = {
        "uid": firebaseUser.uid,
        "email": firebaseUser.email,
        "displayName": firebaseUser.displayName,
        "photoURL": firebaseUser.photoURL,
      };

      final resp = await http.post(
        Uri.parse("$backendBaseUrl/manager/sync"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $idToken",
        },
        body: jsonEncode(payload),
      );

      print('Manager sync status: ${resp.statusCode}');
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (e) {
      print("Error syncing manager profile: $e");
      return false;
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
