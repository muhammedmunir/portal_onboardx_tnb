import 'package:flutter/material.dart';
import 'package:portal_onboardx/services/authadmin_service.dart';
import 'package:portal_onboardx/services/authmanager_service.dart';
import 'package:portal_onboardx/screens/admin/dashboard/admin_dashboard.dart';
import 'package:portal_onboardx/screens/manager/dashboard/manager_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    print('✅ LoginScreen initialized');
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF107966),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.support_agent,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Title
                  const Text(
                    'OnboardX Portal',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF107966),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Multi-Role Access System',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Error Message
                  if (_errorMessage != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: _clearError,
                          ),
                        ],
                      ),
                    ),
                  
                  if (_errorMessage != null) const SizedBox(height: 16),

                  // Tab-based Login
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        // Tab Bar
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            labelColor: const Color(0xFF107966),
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: const Color(0xFF107966),
                            tabs: const [
                              Tab(text: 'Admin'),
                              Tab(text: 'Manager'),
                            ],
                          ),
                        ),
                      
                        // Tab Content
                        SizedBox(
                          height: 400,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _AdminLoginTab(
                                onLoading: (loading) => setState(() => _isLoading = loading),
                                isLoading: _isLoading,
                                onError: (error) => setState(() => _errorMessage = error),
                              ),
                              _ManagerLoginTab(
                                onLoading: (loading) => setState(() => _isLoading = loading),
                                isLoading: _isLoading,
                                onError: (error) => setState(() => _errorMessage = error),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

// Admin Login Tab
class _AdminLoginTab extends StatefulWidget {
  final Function(bool) onLoading;
  final bool isLoading;
  final Function(String) onError;
  
  const _AdminLoginTab({
    required this.onLoading,
    required this.isLoading,
    required this.onError,
  });

  @override
  State<_AdminLoginTab> createState() => _AdminLoginTabState();
}

class _AdminLoginTabState extends State<_AdminLoginTab> {
  final _emailController = TextEditingController(text: 'admin@company.com');
  final _passwordController = TextEditingController(text: 'admin123');
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      widget.onError('Please fill all fields');
      return;
    }

    widget.onLoading(true);
    try {
      final authService = AuthAdminService();
      final result = await authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (result != null && result['success'] == true) {
        // Navigate to admin dashboard
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome Admin ${result['user']?['displayName'] ?? ''}'),
              backgroundColor: Colors.green,
            ),
          );
          print('✅ Admin login successful: ${result['user']?['email']}');
          
          // Navigate to admin dashboard
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const AdminDashboard()),
            (route) => false,
          );
        }
      } else {
        final error = result?['error'] ?? 'Login failed';
        widget.onError(error);
      }
    } catch (e) {
      print('❌ Admin login error: $e');
      widget.onError('Login failed: ${e.toString()}');
    } finally {
      widget.onLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Admin Email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email),
            ),
            onChanged: (_) => widget.onError(''),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            onChanged: (_) => widget.onError(''),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: widget.isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF107966),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: widget.isLoading 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Login as Admin',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Demo: admin@company.com / admin123',
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Manager Login Tab
class _ManagerLoginTab extends StatefulWidget {
  final Function(bool) onLoading;
  final bool isLoading;
  final Function(String) onError;
  
  const _ManagerLoginTab({
    required this.onLoading,
    required this.isLoading,
    required this.onError,
  });

  @override
  State<_ManagerLoginTab> createState() => _ManagerLoginTabState();
}

class _ManagerLoginTabState extends State<_ManagerLoginTab> {
  final _emailController = TextEditingController(text: 'manager@company.com');
  final _passwordController = TextEditingController(text: 'manager123');
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      widget.onError('Please fill all fields');
      return;
    }

    widget.onLoading(true);
    try {
      final authService = AuthManagerService();
      final result = await authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (result != null && result['success'] == true) {
        // Navigate to manager dashboard
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome Manager ${result['user']?['displayName'] ?? ''}'),
              backgroundColor: Colors.green,
            ),
          );
          print('✅ Manager login successful: ${result['user']?['email']}');
          
          // Navigate to manager dashboard
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const ManagerDashboard()),
            (route) => false,
          );
        }
      } else {
        final error = result?['error'] ?? 'Login failed';
        widget.onError(error);
      }
    } catch (e) {
      print('❌ Manager login error: $e');
      widget.onError('Login failed: ${e.toString()}');
    } finally {
      widget.onLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Manager Email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email),
            ),
            onChanged: (_) => widget.onError(''),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            onChanged: (_) => widget.onError(''),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: widget.isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF107966),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: widget.isLoading 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Login as Manager',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Demo: manager@company.com / manager123',
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}