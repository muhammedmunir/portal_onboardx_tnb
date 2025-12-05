import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:portal_onboardx/screens/admin/canteenmanagement/canteen_management_screen.dart';
import 'package:portal_onboardx/screens/admin/officemanagement/office_management_screen.dart';
import 'package:portal_onboardx/screens/admin/parkingmanagement/parking_management_screen.dart';
import 'package:portal_onboardx/screens/admin/teammanagement/team_management_screen.dart';
import 'package:portal_onboardx/screens/admin/usermanagement/user_management_screen.dart';
import 'package:portal_onboardx/services/admin_service.dart';
import 'package:portal_onboardx/services/authadmin_service.dart';
import 'package:portal_onboardx/screens/auth/login_screen.dart';
import 'package:portal_onboardx/services/canteen_management_service.dart';
import 'package:portal_onboardx/services/office_management_service.dart';
import 'package:portal_onboardx/services/parking_management_service.dart';
import 'package:portal_onboardx/services/team_management_service.dart';
import 'package:portal_onboardx/services/user_management_service.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:provider/provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;
  final fb.User? _currentUser = fb.FirebaseAuth.instance.currentUser;

  final List<Widget> _screens = [
    const _AdminHomeScreen(),
    ChangeNotifierProvider(
      create: (context) => UserManagementService(),
      child: const UserManagementScreen(),
    ),
    ChangeNotifierProvider(
      create: (context) => TeamManagementService(),
      child: const TeamManagementScreen(),
    ),
    ChangeNotifierProvider(
      create: (context) => OfficeManagementService(),
      child: const OfficeManagementScreen(),
    ),
    ChangeNotifierProvider(
      create: (context) => ParkingManagementService(),
      child: const ParkingManagementScreen(),
    ),
    ChangeNotifierProvider(
      create: (context) => CanteenManagementService(),
      child: const CanteenManagementScreen(),
    ),
    // ChangeNotifierProvider(
    //   create: (context) => DepartmentManagementService(),
    //   child: const DepartmentManagementScreen(),
    // ),
  ];

  final List<String> _screenTitles = [
    'Admin Dashboard',
    'User Management',
    'Team Management',
    'Office Management',
    'Parking Management',
    'Canteen Management',
    // 'Department Management',
  ];

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AdminService()),
      ],
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Text(_screenTitles[_currentIndex]),
            ],
          ),
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.black12,
          actions: [
            // User Info
            Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _currentUser?.displayName ?? 'Admin User',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _currentUser?.email ?? 'admin@company.com',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: AppColors.primaryColor,
                  child: Text(
                    _currentUser?.email?.substring(0, 1).toUpperCase() ?? 'A',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'logout') {
                      _showLogoutDialog(context);
                    } else if (value == 'profile') {
                      _showProfileDialog(context);
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem<String>(
                      value: 'profile',
                      child: Row(
                        children: [
                          Icon(Icons.person, size: 20),
                          SizedBox(width: 8),
                          Text('Profile'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Logout', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        body: _screens[_currentIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            selectedItemColor: AppColors.primaryColor,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 8,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
              BottomNavigationBarItem(icon: Icon(Icons.groups), label: 'Teams'),
              BottomNavigationBarItem(
                icon: Icon(Icons.business),
                label: 'Offices',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.local_parking),
                label: 'Parking',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.restaurant),
                label: 'Canteens',
              ),
              // BottomNavigationBarItem(
              //   icon: Icon(Icons.business_center),
              //   label: 'Departments',
              // ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout Confirmation'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authService = AuthAdminService();
              await authService.signOut();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primaryColor,
                child: Text(
                  _currentUser?.email?.substring(0, 1).toUpperCase() ?? 'A',
                  style: const TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildProfileInfo(
              'Name',
              _currentUser?.displayName ?? 'System Administrator',
            ),
            _buildProfileInfo(
              'Email',
              _currentUser?.email ?? 'admin@company.com',
            ),
            _buildProfileInfo('Role', 'Administrator'),
            _buildProfileInfo('User ID', _currentUser?.uid ?? 'N/A'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// Admin Home Screen
class _AdminHomeScreen extends StatefulWidget {
  const _AdminHomeScreen();

  @override
  State<_AdminHomeScreen> createState() => __AdminHomeScreenState();
}

class __AdminHomeScreenState extends State<_AdminHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh stats ketika screen pertama kali dimuat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminService = Provider.of<AdminService>(context, listen: false);
      adminService.refreshStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminService = Provider.of<AdminService>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, Administrator!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your portal system efficiently',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      adminService.refreshStats();
                    },
                    tooltip: 'Refresh Stats',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Quick Stats
          Row(
            children: [
              Text(
                'System Statistics',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              if (adminService.isLoading)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Responsive Grid Layout dengan rectangle cards
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              
              if (screenWidth > 1200) {
                // Desktop/Large Web - 4 kolom dengan aspect ratio yang lebih memanjang
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.8, // Sedikit lebih pendek dari sebelumnya
                  children: _buildStatCards(adminService),
                );
              } else if (screenWidth > 900) {
                // Tablet/Large Mobile Landscape - 3 kolom
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.5, // Sedikit lebih pendek
                  children: _buildStatCards(adminService),
                );
              } else if (screenWidth > 600) {
                // Tablet Portrait - 2 kolom
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.3, // Sedikit lebih pendek
                  children: _buildStatCards(adminService),
                );
              } else {
                // Mobile - 1 kolom untuk mobile agar lebih mudah dibaca
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 1,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 4.0, // Lebih pendek dari sebelumnya (3.5)
                  children: _buildStatCards(adminService),
                );
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  List<Widget> _buildStatCards(AdminService adminService) {
    final statCards = [
      _StatCard(
        title: 'Total Users',
        value: adminService.stats['totalUsers']?.toString() ?? '0',
        icon: Icons.people,
        color: Colors.blue,
      ),
      _StatCard(
        title: 'Managers',
        value: adminService.stats['totalManagers']?.toString() ?? '0',
        icon: Icons.manage_accounts,
        color: Colors.green,
      ),
      _StatCard(
        title: 'Support Staff',
        value: adminService.stats['totalSupports']?.toString() ?? '0',
        icon: Icons.support_agent,
        color: Colors.orange,
      ),
      _StatCard(
        title: 'Teams',
        value: adminService.stats['totalTeams']?.toString() ?? '0',
        icon: Icons.groups,
        color: Colors.purple,
      ),
      _StatCard(
        title: 'Offices',
        value: adminService.stats['totalOffices']?.toString() ?? '0',
        icon: Icons.business,
        color: Colors.brown,
      ),
      _StatCard(
        title: 'Parking Spots',
        value: adminService.stats['totalParking']?.toString() ?? '0',
        icon: Icons.local_parking,
        color: Colors.indigo,
      ),
      _StatCard(
        title: 'Canteens',
        value: adminService.stats['totalCanteens']?.toString() ?? '0',
        icon: Icons.restaurant,
        color: Colors.pink,
      ),
      _StatCard(
        title: 'Learnings',
        value: adminService.stats['totalLearnings']?.toString() ?? '0',
        icon: Icons.library_books,
        color: Colors.teal,
      ),
      // _StatCard(
      //   title: 'Departments',
      //   value: adminService.stats['totalDepartments']?.toString() ?? '0',
      //   icon: Icons.business_center,
      //   color: Colors.deepOrange,
      // ),
    ];

    // Wrap each card with Center untuk alignment
    return statCards.map((card) => Center(child: card)).toList();
  }
}

// Improved Compact Rectangle Stat Card Widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 900;
    final isWeb = screenWidth >= 1200;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.08),
              color.withOpacity(0.03),
            ],
          ),
          border: Border.all(
            color: color.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Padding(
          padding: isMobile 
              ? const EdgeInsets.symmetric(horizontal: 20, vertical: 12) // Reduced vertical padding
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 16), // Reduced vertical padding
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left side - Icon and Title
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    // Icon Container
                    Container(
                      padding: const EdgeInsets.all(10), // Slightly smaller
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        icon, 
                        color: color, 
                        size: isMobile ? 20 : 22, // Slightly smaller
                      ),
                    ),
                    const SizedBox(width: 12), // Reduced spacing
                    
                    // Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: isMobile ? 13 : 14, // Slightly smaller
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3), // Reduced spacing
                          Container(
                            height: 2, // Thinner progress bar
                            width: isMobile ? 28 : 32, // Shorter progress bar
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 12), // Reduced spacing
              
              // Right side - Count Label and Value
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Count Label - moved to top
                    Text(
                      'Count',
                      style: TextStyle(
                        fontSize: isMobile ? 10 : 11, // Slightly smaller
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2), // Reduced spacing
                    
                    // Value
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: Text(
                        value,
                        key: ValueKey(value),
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24, // Slightly smaller
                          fontWeight: FontWeight.bold,
                          color: color,
                          shadows: [
                            Shadow(
                              color: color.withOpacity(0.2),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}