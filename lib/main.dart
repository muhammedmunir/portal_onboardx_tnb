// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:portal_onboardx/firebase_options.dart';
import 'package:portal_onboardx/screens/auth/login_screen.dart';

// Services
import 'package:portal_onboardx/services/user_management_service.dart';
import 'package:portal_onboardx/services/admin_service.dart';
import 'package:portal_onboardx/services/team_management_service.dart';
import 'package:portal_onboardx/services/office_management_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialized successfully');

    // Run app wrapped with providers
    runApp(_buildWithProviders(const MyApp()));
  } catch (e, st) {
    debugPrint('❌ Firebase initialization failed: $e');
    debugPrint('$st');

    // Still wrap ErrorApp with providers so dialogs or other widgets that rely on providers won't crash.
    runApp(_buildWithProviders(const ErrorApp()));
  }
}

/// Helper to wrap any app with the required providers.
/// Add all ChangeNotifier providers your app screens expect here.
Widget _buildWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<UserManagementService>(
        create: (_) => UserManagementService(),
      ),
      ChangeNotifierProvider<AdminService>(
        create: (_) => AdminService(),
      ),

      // Added providers required by TeamManagementScreen and related UI:
      ChangeNotifierProvider<TeamManagementService>(
        create: (_) => TeamManagementService(),
      ),
      ChangeNotifierProvider<OfficeManagementService>(
        create: (_) => OfficeManagementService(),
      ),

      // If you have other global services, register them here.
    ],
    child: child,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OnboardX Portal',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ErrorApp extends StatelessWidget {
  const ErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.red[50],
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 20),
              const Text(
                'Firebase Initialization Failed',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Please check your Firebase configuration',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Attempt a restart by re-running the app with providers.
                  // Note: This does not reinitialize Firebase; restart the app process if needed.
                  runApp(_buildWithProviders(const MyApp()));
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
