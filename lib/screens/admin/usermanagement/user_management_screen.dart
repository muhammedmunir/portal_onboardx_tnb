// user_management_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_onboardx/services/user_management_service.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:portal_onboardx/utils/helpers.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = Provider.of<UserManagementService>(context, listen: false);
      service.loadUsers();
      service.fetchTeams();
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddUserDialog({required bool isEditing, Map<String, dynamic>? user, String? userType}) async {
    final userService = Provider.of<UserManagementService>(context, listen: false);
    await showDialog(
      context: context,
      builder: (ctx) {
        return AddEditUserDialog(
          isEditing: isEditing,
          existingUser: user,
          existingUserType: userType,
        );
      },
    );
    await userService.loadUsers();
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search by name, email or phone...',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        isDense: true,
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  FocusScope.of(context).unfocus();
                },
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userService = Provider.of<UserManagementService>(context);
    final managers = userService.managers;
    final platformUsers = userService.platformUsers;

    // Apply client-side search
    List<dynamic> filteredManagers = managers;
    List<dynamic> filteredUsers = platformUsers;
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filteredManagers = managers.where((m) {
        try {
          final map = (m as Map).cast<String, dynamic>();
          final name = (map['full_name'] ?? '').toString().toLowerCase();
          final email = (map['email'] ?? '').toString().toLowerCase();
          final phone = (map['phone_number'] ?? '').toString().toLowerCase();
          return name.contains(q) || email.contains(q) || phone.contains(q);
        } catch (_) {
          return false;
        }
      }).toList();

      filteredUsers = platformUsers.where((u) {
        try {
          final map = (u as Map).cast<String, dynamic>();
          final name = (map['full_name'] ?? '').toString().toLowerCase();
          final email = (map['email'] ?? '').toString().toLowerCase();
          final phone = (map['phone_number'] ?? '').toString().toLowerCase();
          return name.contains(q) || email.contains(q) || phone.contains(q);
        } catch (_) {
          return false;
        }
      }).toList();
    }

    final int totalManagers = managers.length;
    final int totalUsers = platformUsers.length;
    final int totalAllUsers = totalManagers + totalUsers;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.people, color: AppColors.primaryColor, size: 24),
                    const SizedBox(width: 12),
                    const Text(
                      'User Management',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () => _openAddUserDialog(isEditing: false),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Manager'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            // Search
            _buildSearchBar(),
            const SizedBox(height: 12),

            // Stats cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Total Users',
                    value: totalAllUsers.toString(),
                    color: Colors.blue,
                    icon: Icons.person_pin,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Managers',
                    value: totalManagers.toString(),
                    color: Colors.orange,
                    icon: Icons.manage_accounts,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Users',
                    value: totalUsers.toString(),
                    color: Colors.green,
                    icon: Icons.people_alt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Tabs + lists
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: AppColors.primaryColor,
                      unselectedLabelColor: Colors.grey,
                      tabs: const [
                        Tab(text: 'Managers'),
                        Tab(text: 'Users'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 420,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildUserList(
                            users: filteredManagers,
                            userType: 'manager',
                            userService: userService,
                            emptyMessage: 'No managers found',
                          ),
                          _buildUserList(
                            users: filteredUsers,
                            userType: 'user',
                            userService: userService,
                            emptyMessage: 'No users found',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                const SizedBox(height: 6),
                Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList({
    required List<dynamic> users,
    required String userType,
    required UserManagementService userService,
    required String emptyMessage,
  }) {
    return userService.isLoading
        ? const Center(child: CircularProgressIndicator())
        : users.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline, size: 48, color: Colors.grey),
                    const SizedBox(height: 8),
                    Text(emptyMessage, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () async => await userService.loadUsers(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = (users[index] as Map).cast<String, dynamic>();
                    return UserListItem(
                      user: user,
                      userType: userType,
                      onEdit: () => _openAddUserDialog(isEditing: true, user: user, userType: userType),
                      onDelete: () async {
                        await _deleteUser(user, userType, userService);
                        await userService.loadUsers();
                      },
                    );
                  },
                ),
              );
  }

  Future<void> _deleteUser(Map<String, dynamic> user, String userType, UserManagementService userService) async {
    final confirmed = await Helpers.showConfirmationDialog(
      context,
      title: 'Delete User',
      message: 'Are you sure you want to delete ${user['full_name']}?',
      confirmText: 'Delete',
    );

    if (!confirmed) return;

    final id = user['_id'] ?? user['id'] ?? user['uid'];
    if (id == null) {
      Helpers.showErrorSnackBar(context, 'Cannot find user id');
      return;
    }

    bool success;
    if (userType == 'manager') {
      success = await userService.deleteManager(id.toString());
    } else {
      success = await userService.deletePlatformUser(id.toString());
    }

    if (success && mounted) {
      Helpers.showSuccessSnackBar(context, 'User deleted successfully');
      await userService.loadUsers();
    } else if (mounted) {
      Helpers.showErrorSnackBar(context, 'Failed to delete user');
    }
  }
}

class UserListItem extends StatelessWidget {
  final Map<String, dynamic> user;
  final String userType;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const UserListItem({
    super.key,
    required this.user,
    required this.userType,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    String? teamName;
    dynamic matchedTeam;
    try {
      if (user['team_name'] != null) {
        teamName = user['team_name']?.toString();
      } else if (user['team'] != null) {
        final teamObj = user['team'];
        if (teamObj is Map && (teamObj['work_team'] != null || teamObj['no_team'] != null)) {
          teamName = teamObj['work_team']?.toString() ?? (teamObj['no_team'] != null ? 'Team ${teamObj['no_team']}' : null);
          matchedTeam = teamObj;
        } else {
          teamName = teamObj?.toString();
        }
      } else {
        final teams = Provider.of<UserManagementService>(context, listen: false).teams;
        if (teams.isNotEmpty) {
          dynamic found;
          try {
            final teamKey = user['team_id'] ?? user['team_no'] ?? user['team'];
            if (teamKey != null) {
              found = teams.firstWhere((t) {
                final tid = (t['_id'] ?? t['id'])?.toString();
                final tno = t['no_team'] != null ? t['no_team'].toString() : null;
                return (tid != null && tid == teamKey.toString()) || (tno != null && tno == teamKey.toString());
              });
            }
          } catch (e) {
            found = null;
          }
          if (found != null) {
            matchedTeam = found;
            teamName = (found['work_team'] ?? (found['no_team'] != null ? 'Team ${found['no_team']}' : null) ?? found['_id']?.toString())?.toString();
          }
        }
      }
    } catch (_) {
      teamName = null;
    }

    int? teamMemberCount;
    try {
      if (userType == 'manager') {
        final service = Provider.of<UserManagementService>(context, listen: false);
        final allPlatformUsers = service.platformUsers;
        final teams = service.teams;

        String? managerTeamId = user['team_id']?.toString();
        dynamic teamObj;
        if (managerTeamId != null && teams.isNotEmpty) {
          try {
            teamObj = teams.firstWhere((t) {
              final tid = (t['_id'] ?? t['id'])?.toString();
              return tid != null && tid == managerTeamId;
            });
          } catch (_) {
            teamObj = null;
          }
        } else if (matchedTeam != null) {
          teamObj = matchedTeam;
        }

        if (teamObj != null && teamObj['no_team'] != null) {
          final noTeamVal = teamObj['no_team'].toString();
          teamMemberCount = allPlatformUsers.where((u) {
            try {
              return u != null && (u['team_no'] != null) && u['team_no'].toString() == noTeamVal;
            } catch (_) {
              return false;
            }
          }).length;
        } else if (managerTeamId != null) {
          teamMemberCount = allPlatformUsers.where((u) {
            try {
              final uTeamId = (u['team_id'] ?? u['team'])?.toString();
              return uTeamId != null && uTeamId == managerTeamId;
            } catch (_) {
              return false;
            }
          }).length;
        } else {
          teamMemberCount = null;
        }
      }
    } catch (_) {
      teamMemberCount = null;
    }

    Future<void> _showTeamMembersModal() async {
      final service = Provider.of<UserManagementService>(context, listen: false);
      final allPlatformUsers = service.platformUsers;

      String? teamId = matchedTeam != null ? (matchedTeam['_id']?.toString() ?? matchedTeam['id']?.toString()) : (user['team_id']?.toString());
      String? teamNo = matchedTeam != null && matchedTeam['no_team'] != null ? matchedTeam['no_team'].toString() : (user['team_no']?.toString());

      final members = allPlatformUsers.where((u) {
        try {
          if (u == null) return false;
          final uTeamNo = u['team_no'] != null ? u['team_no'].toString() : null;
          final uTeamId = (u['team_id'] ?? u['team']) != null ? (u['team_id'] ?? u['team']).toString() : null;
          if (teamNo != null && uTeamNo != null && uTeamNo == teamNo) return true;
          if (teamId != null && uTeamId != null && uTeamId == teamId) return true;
          return false;
        } catch (_) {
          return false;
        }
      }).toList();

      await showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: Text(teamName != null ? 'Members of $teamName' : 'Team Members'),
            content: SizedBox(
              width: 400,
              height: 300,
              child: members.isEmpty
                  ? const Center(child: Text('No members found'))
                  : ListView.separated(
                      itemCount: members.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (c, i) {
                        final m = (members[i] as Map).cast<String, dynamic>();
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueGrey,
                            child: Text(_getInitials(m['full_name'] ?? m['email'] ?? 'U')),
                          ),
                          title: Text(m['full_name'] ?? 'Unknown'),
                          subtitle: Text(m['email'] ?? 'No email'),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
            ],
          );
        },
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRoleColor(userType),
          child: Text(_getInitials(user['full_name'] ?? 'U'), style: const TextStyle(color: Colors.white)),
        ),
        title: Text(user['full_name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (user['email'] != null && (user['email'] as String).isNotEmpty)
                  Chip(
                    label: Text('Email: ${user['email']}', style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.grey.withOpacity(0.08),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  ),
                if (user['phone_number'] != null && (user['phone_number'].toString()).isNotEmpty)
                  Chip(
                    label: Text('Phone: ${user['phone_number']}', style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.grey.withOpacity(0.08),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  ),
                if (user['work_type'] != null && (user['work_type'] as String).isNotEmpty)
                  Chip(
                    label: Text('Work Type: ${user['work_type']}', style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.grey.withOpacity(0.08),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  ),

                // Interactive team chip (shows no + name if available)
                if (teamName != null && teamName.isNotEmpty)
                  InkWell(
                    onTap: _showTeamMembersModal,
                    borderRadius: BorderRadius.circular(16),
                    child: Chip(
                      label: Text('Team: $teamName', style: const TextStyle(fontSize: 12)),
                      backgroundColor: Colors.orange.withOpacity(0.08),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    ),
                  ),

                // Members count separate chip
                if (teamMemberCount != null)
                  InkWell(
                    onTap: _showTeamMembersModal,
                    borderRadius: BorderRadius.circular(16),
                    child: Chip(
                      label: Text('Members: $teamMemberCount', style: const TextStyle(fontSize: 12)),
                      backgroundColor: Colors.orange.withOpacity(0.08),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    ),
                  ),

                // Fallback: if user & only team_no exists, show team number chip
                if (userType == 'user' && (teamName == null || teamName.isEmpty) && user['team_no'] != null)
                  Chip(
                    label: Text('Team: ${user['team_no']}', style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.orange.withOpacity(0.08),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) => role == 'manager' ? Colors.orange : Colors.blue;

  String _getInitials(String name) {
    try {
      final parts = name.toString().split(RegExp(r'\s+')).where((s) => s.trim().isNotEmpty).toList();
      if (parts.isEmpty) return 'U';
      if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
      final first = parts[0][0];
      final second = parts[1][0];
      return (first + second).toUpperCase();
    } catch (_) {
      return 'U';
    }
  }
}

/// Add/Edit dialog (manager creation only; edit allowed for both manager & user)
class AddEditUserDialog extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? existingUser;
  final String? existingUserType;

  const AddEditUserDialog({
    super.key,
    required this.isEditing,
    this.existingUser,
    this.existingUserType,
  });

  @override
  State<AddEditUserDialog> createState() => _AddEditUserDialogState();
}

class _AddEditUserDialogState extends State<AddEditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // selected team values
  String? _selectedTeamId; // Mongo _id
  String? _selectedTeamNo; // no_team as string

  List<dynamic> _teams = [];
  bool _loading = false;
  final TextEditingController _teamFieldController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final service = Provider.of<UserManagementService>(context, listen: false);
    _teams = service.teams;

    if (widget.isEditing && widget.existingUser != null) {
      final u = widget.existingUser!;
      _fullNameController.text = (u['full_name'] ?? '').toString();
      _emailController.text = (u['email'] ?? '').toString();
      if (u['team_id'] != null) _selectedTeamId = u['team_id']?.toString();
      if (u['team_no'] != null) _selectedTeamNo = u['team_no']?.toString();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final display = _getSelectedTeamDisplay();
        if (display != null) _teamFieldController.text = display;
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final service = Provider.of<UserManagementService>(context, listen: false);
      await service.fetchTeams();
      setState(() {
        _teams = service.teams;
      });
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _teamFieldController.dispose();
    super.dispose();
  }

  String? _getSelectedTeamDisplay() {
    try {
      if (_selectedTeamId != null && _teams.isNotEmpty) {
        final found = _teams.firstWhere((t) => (t['_id']?.toString() ?? t['id']?.toString()) == _selectedTeamId, orElse: () => null);
        if (found != null) return _getTeamDisplayName(found);
      }
      if (_selectedTeamNo != null && _teams.isNotEmpty) {
        final found = _teams.firstWhere((t) => t['no_team'] != null && t['no_team'].toString() == _selectedTeamNo, orElse: () => null);
        if (found != null) return _getTeamDisplayName(found);
        return 'Team ${_selectedTeamNo}';
      }
    } catch (_) {}
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final userService = Provider.of<UserManagementService>(context, listen: false);
    final data = <String, dynamic>{'email': _emailController.text.trim(), 'full_name': _fullNameController.text.trim()};
    bool success = false;

    if (widget.isEditing) {
      final id = widget.existingUser?['_id'] ?? widget.existingUser?['id'] ?? widget.existingUser?['uid'];
      if (id == null) {
        Helpers.showErrorSnackBar(context, 'Cannot find user id to update');
        setState(() => _loading = false);
        return;
      }

      if (widget.existingUserType == 'manager') {
        final updateData = <String, dynamic>{};
        if (_selectedTeamId != null) updateData['team_id'] = _selectedTeamId;
        else if (_selectedTeamNo != null) {
          try {
            final found = _teams.firstWhere((t) => t['no_team'] != null && t['no_team'].toString() == _selectedTeamNo);
            if (found != null && found['_id'] != null) updateData['team_id'] = found['_id'].toString();
          } catch (_) {}
        }
        if (_fullNameController.text.trim().isNotEmpty) updateData['full_name'] = _fullNameController.text.trim();

        if (updateData.isEmpty) {
          Helpers.showErrorSnackBar(context, 'No changes to update');
          setState(() => _loading = false);
          return;
        }

        success = await userService.updateManager(id.toString(), updateData);
      } else {
        final platformData = <String, dynamic>{};
        if (_fullNameController.text.trim().isNotEmpty) platformData['full_name'] = _fullNameController.text.trim();

        if (_selectedTeamNo != null) {
          try {
            platformData['team_no'] = int.parse(_selectedTeamNo!);
          } catch (_) {
            platformData['team_no'] = int.tryParse(_selectedTeamNo!);
          }
        } else if (_selectedTeamId != null) {
          try {
            final found = _teams.firstWhere((t) => (t['_id']?.toString() ?? t['id']?.toString()) == _selectedTeamId, orElse: () => null);
            if (found != null && found['no_team'] != null) {
              platformData['team_no'] = found['no_team'] is int ? found['no_team'] : int.parse(found['no_team'].toString());
            }
          } catch (_) {}
        }

        if (!platformData.containsKey('team_no')) {
          Helpers.showErrorSnackBar(context, 'Please select a Team');
          setState(() => _loading = false);
          return;
        }

        if (platformData.isEmpty) {
          Helpers.showErrorSnackBar(context, 'No changes to update');
          setState(() => _loading = false);
          return;
        }

        success = await userService.updatePlatformUser(id.toString(), platformData);
      }
    } else {
      // create manager
      final password = _passwordController.text;
      if (password.isEmpty) {
        Helpers.showErrorSnackBar(context, 'Password is required for new manager');
        setState(() => _loading = false);
        return;
      }
      data['password'] = password;

      String? teamIdToSend;
      if (_selectedTeamId != null) teamIdToSend = _selectedTeamId;
      else if (_selectedTeamNo != null) {
        try {
          final found = _teams.firstWhere((t) => t['no_team'] != null && t['no_team'].toString() == _selectedTeamNo);
          if (found != null && found['_id'] != null) teamIdToSend = found['_id'].toString();
        } catch (_) {}
      }

      if (teamIdToSend == null) {
        Helpers.showErrorSnackBar(context, 'Please select a Team for the manager');
        setState(() => _loading = false);
        return;
      }
      data['team_id'] = teamIdToSend;
      success = await userService.createManager(data);
    }

    setState(() => _loading = false);

    if (success && mounted) {
      Helpers.showSuccessSnackBar(context, widget.isEditing ? 'User updated successfully' : 'Manager created successfully');
      Navigator.of(context).pop();
    } else if (mounted) {
      Helpers.showErrorSnackBar(context, 'Failed to save user');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditingManager = widget.isEditing && widget.existingUserType == 'manager';
    final isEditingPlatformUser = widget.isEditing && widget.existingUserType == 'user';
    final service = Provider.of<UserManagementService>(context);

    _teams = service.teams;

    final elevatedStyle = ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

    final outlinedStyle = OutlinedButton.styleFrom(
      foregroundColor: Colors.black87,
      side: BorderSide(color: AppColors.primaryColor.withOpacity(0.8)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Edit ${isEditingManager ? 'Manager' : 'Platform User'}' : 'Add New Manager',
        style: const TextStyle(color: Colors.black87),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 480,
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Please enter full name' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
                readOnly: widget.isEditing,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter email';
                  if (!v.contains('@')) return 'Please enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              if (!widget.isEditing || isEditingManager)
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(labelText: widget.isEditing ? 'Password (leave blank to keep unchanged)' : 'Password', border: const OutlineInputBorder()),
                  obscureText: true,
                  validator: widget.isEditing ? null : (v) => v == null || v.isEmpty ? 'Password is required' : null,
                ),
              if (!widget.isEditing || isEditingManager) const SizedBox(height: 12),

              Align(alignment: Alignment.centerLeft, child: Text('Team (required)', style: TextStyle(fontSize: 12, color: Colors.grey[700]))),
              const SizedBox(height: 6),

              Autocomplete<String>(
                initialValue: TextEditingValue(text: _teamFieldController.text),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (_teams.isEmpty) return const Iterable<String>.empty();
                  if (textEditingValue.text.trim() == '') {
                    return _teams.map((t) => _getTeamDisplayName(t));
                  }
                  return _teams.map((t) => _getTeamDisplayName(t)).where((option) => option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
                },
                onSelected: (selection) {
                  dynamic found;
                  try {
                    found = _teams.firstWhere((t) => _getTeamDisplayName(t) == selection);
                  } catch (_) {
                    found = null;
                  }
                  if (found != null) {
                    setState(() {
                      _selectedTeamId = found['_id']?.toString() ?? found['id']?.toString();
                      _selectedTeamNo = found['no_team'] != null ? found['no_team'].toString() : null;
                      _teamFieldController.text = _getTeamDisplayName(found);
                    });
                  }
                },
                fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                  controller.text = _teamFieldController.text;
                  controller.selection = TextSelection.fromPosition(TextPosition(offset: controller.text.length));
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Search / select team (showing no + name)'),
                    onChanged: (v) {
                      setState(() {
                        _selectedTeamId = null;
                        _selectedTeamNo = null;
                        _teamFieldController.text = v;
                      });
                    },
                    validator: (_) {
                      if (!_isValidTeamSelected()) return 'Please select a team';
                      return null;
                    },
                  );
                },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      child: Container(
                        width: 400,
                        color: Colors.white,
                        child: ListView(padding: const EdgeInsets.all(8.0), shrinkWrap: true, children: options.map((opt) {
                          return ListTile(title: Text(opt), onTap: () => onSelected(opt));
                        }).toList()),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: ElevatedButton(onPressed: _loading ? null : _save, style: elevatedStyle, child: Text(widget.isEditing ? 'Update User' : 'Save Manager', style: const TextStyle(color: Colors.white))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(onPressed: _loading ? null : () => Navigator.of(context).pop(), style: outlinedStyle, child: const Text('Cancel', style: TextStyle(color: Colors.black87))),
                ),
              ]),
              if (_loading) const SizedBox(height: 12),
              if (_loading) const CircularProgressIndicator(),
            ]),
          ),
        ),
      ),
    );
  }

  // Show "Team N — Name" if both exist, otherwise fallback
  String _getTeamDisplayName(dynamic team) {
    try {
      final workTeam = team['work_team']?.toString();
      final noTeam = team['no_team'] != null ? team['no_team'].toString() : null;
      final id = team['_id']?.toString() ?? team['id']?.toString();

      if (workTeam != null && workTeam.isNotEmpty && noTeam != null && noTeam.isNotEmpty) {
        return '$noTeam — $workTeam';
      }
      if (workTeam != null && workTeam.isNotEmpty) return workTeam;
      if (noTeam != null && noTeam.isNotEmpty) return 'Team $noTeam';
      return id ?? 'Unknown Team';
    } catch (_) {
      return 'Unknown Team';
    }
  }

  bool _isValidTeamSelected() {
    return (_selectedTeamId != null && _selectedTeamId!.isNotEmpty) || (_selectedTeamNo != null && _selectedTeamNo!.isNotEmpty);
  }
}
