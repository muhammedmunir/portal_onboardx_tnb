// lib/screens/admin/teammanagement/team_management_screen.dart
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_onboardx/services/team_management_service.dart';
import 'package:portal_onboardx/services/office_management_service.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:portal_onboardx/utils/helpers.dart';

class TeamManagementScreen extends StatefulWidget {
  const TeamManagementScreen({super.key});

  @override
  State<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends State<TeamManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _workTeamController = TextEditingController();
  final _towerController = TextEditingController();
  final _levelController = TextEditingController();

  String? _selectedOfficeId;
  Map<String, dynamic>? _selectedOfficeMap;

  int? _generatedTeamNumber;
  String? _editingTeamNo;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Provider.of<TeamManagementService>(context, listen: false).loadTeams();
      } catch (e) {
        if (kDebugMode) print('TeamManagementService provider not found: $e');
      }
      try {
        Provider.of<OfficeManagementService>(context, listen: false).loadOffices();
      } catch (e) {
        if (kDebugMode) print('OfficeManagementService provider not found: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    TeamManagementService? teamService;
    OfficeManagementService? officeService;
    List<dynamic> teams = [];
    List<dynamic> offices = [];

    try {
      teamService = Provider.of<TeamManagementService>(context);
      teams = teamService.teams;
    } catch (e) {
      if (kDebugMode) print('TeamManagementService provider not found in build: $e');
      teams = [];
    }

    try {
      officeService = Provider.of<OfficeManagementService>(context);
      offices = officeService.offices;
    } catch (e) {
      if (kDebugMode) print('OfficeManagementService provider not found in build: $e');
      offices = [];
    }

    final teamLoading = teamService?.isLoading ?? false;

    // Stats
    final int totalTeams = teams.length;
    final int withOfficeAssigned = teams.where((t) {
      try {
        return (t['work_place'] != null && t['work_place'].toString().isNotEmpty);
      } catch (_) {
        return false;
      }
    }).length;
    final int withOfficeLocation = teams.where((t) {
      try {
        final od = t['office_details'];
        if (od != null && od is Map) {
          return od['lat'] != null && od['lng'] != null;
        }
        return false;
      } catch (_) {
        return false;
      }
    }).length;

    // Header add button style mirroring user_management_screen.dart
    final headerButtonStyle = ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          // Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(children: [
                const Icon(Icons.groups, color: AppColors.primaryColor, size: 24),
                const SizedBox(width: 12),
                const Text('Team Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () => _openTeamDialog(isEditing: false, teams: teams, offices: offices),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Team'),
                  style: headerButtonStyle,
                ),
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // -----------------------------
          // Statistics Cards (team-focused)
          // -----------------------------
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Teams',
                  value: totalTeams.toString(),
                  color: Colors.blue,
                  icon: Icons.group,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'With Office Assigned',
                  value: withOfficeAssigned.toString(),
                  color: Colors.green,
                  icon: Icons.business,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'With Office Location',
                  value: withOfficeLocation.toString(),
                  color: Colors.orange,
                  icon: Icons.location_on,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Teams list card
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(children: [
                  Expanded(
                    child: teamLoading
                        ? const Center(child: CircularProgressIndicator())
                        : teams.isEmpty
                            ? const Center(
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Icon(Icons.groups_outlined, size: 48, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text('No teams found', style: TextStyle(color: Colors.grey)),
                                ]),
                              )
                            : RefreshIndicator(
                                onRefresh: () async {
                                  await teamService!.loadTeams();
                                },
                                child: ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: teams.length,
                                  itemBuilder: (context, index) {
                                    final team = teams[index] as Map<String, dynamic>;
                                    return TeamListItem(
                                      team: team,
                                      onEdit: () => _openTeamDialog(isEditing: true, team: team, teams: teams, offices: offices),
                                      onDelete: () => _deleteTeam(team, teamService),
                                    );
                                  },
                                ),
                              ),
                  ),
                ]),
              ),
            ),
          ),
        ]),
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
        child: Row(children: [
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
        ]),
      ),
    );
  }

  /// Open add/edit dialog (AlertDialog style but buttons inside form row like UserManagement)
  void _openTeamDialog({
    required bool isEditing,
    Map<String, dynamic>? team,
    required List<dynamic> teams,
    required List<dynamic> offices,
  }) {
    // reset
    _formKey.currentState?.reset();
    _workTeamController.clear();
    _towerController.clear();
    _levelController.clear();
    _selectedOfficeId = null;
    _selectedOfficeMap = null;
    _isProcessing = false;
    _editingTeamNo = null;
    _generatedTeamNumber = null;

    if (isEditing && team != null) {
      _editingTeamNo = team['no_team']?.toString();
      _workTeamController.text = team['work_team'] ?? '';
      _towerController.text = team['tower'] ?? '';
      _levelController.text = team['level'] ?? '';
      // set selected office if present
      if (team['office_details'] != null && team['office_details'] is Map) {
        _selectedOfficeMap = Map<String, dynamic>.from(team['office_details']);
        _selectedOfficeId = (_selectedOfficeMap!['_id'] ?? _selectedOfficeMap!['id'] ?? _selectedOfficeMap!['work_place'])?.toString();
      } else if (team['work_place'] != null) {
        final found = offices.firstWhere(
          (o) =>
              (o is Map &&
                  ((o['_id']?.toString() == team['work_place']?.toString()) ||
                      (o['id']?.toString() == team['work_place']?.toString()) ||
                      (o['work_place']?.toString() == team['work_place']?.toString()))),
          orElse: () => null,
        );
        if (found != null && found is Map<String, dynamic>) {
          _selectedOfficeMap = Map<String, dynamic>.from(found);
          _selectedOfficeId = (_selectedOfficeMap!['_id'] ?? _selectedOfficeMap!['id'])?.toString();
        }
      }
      try {
        final existing = int.tryParse(team['no_team']?.toString() ?? '');
        if (existing != null) _generatedTeamNumber = existing;
      } catch (_) {}
    } else {
      // create: generate unique 4-digit
      _generatedTeamNumber = _generateUnique4DigitTeamNo(teams);
    }

    // Dialog button styles matched to user_management_screen.dart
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

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Team' : 'Add New Team', style: const TextStyle(color: Colors.black87)),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 480,
              child: Form(
                key: _formKey,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  // Team Name only (team no hidden)
                  TextFormField(
                    controller: _workTeamController,
                    decoration: const InputDecoration(labelText: 'Team Name', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Please enter team name' : null,
                  ),
                  const SizedBox(height: 12),

                  // Office (Autocomplete) - label + field
                  Align(alignment: Alignment.centerLeft, child: Text('Office (required)', style: TextStyle(fontSize: 12, color: Colors.grey[700]))),
                  const SizedBox(height: 6),
                  Autocomplete<String>(
                    initialValue: TextEditingValue(
                      text: _selectedOfficeId != null
                          ? (offices.firstWhere((o) {
                                      try {
                                        final oid = (o['_id'] ?? o['id'] ?? o['work_place']);
                                        return oid != null && oid.toString() == _selectedOfficeId;
                                      } catch (_) {
                                        return false;
                                      }
                                    })['work_place'] ??
                                _selectedOfficeId)
                            .toString()
                          : '',
                    ),
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (offices.isEmpty) return const Iterable<String>.empty();
                      final q = textEditingValue.text;
                      if (q == '') {
                        return offices.map((o) => (o['work_place'] ?? o['_id'] ?? '').toString()).where((s) => s.isNotEmpty);
                      }
                      return offices
                          .map((o) => (o['work_place'] ?? o['_id'] ?? '').toString())
                          .where((option) => option.toLowerCase().contains(q.toLowerCase()));
                    },
                    onSelected: (selection) {
                      dynamic found;
                      try {
                        found = offices.firstWhere((o) {
                          final label = (o['work_place'] ?? o['_id'] ?? '').toString();
                          return label == selection;
                        });
                      } catch (_) {
                        found = null;
                      }
                      if (found != null) {
                        final dynamic val = found['_id'] ?? found['id'] ?? found['work_place'];
                        setState(() {
                          _selectedOfficeId = val != null ? val.toString() : null;
                          _selectedOfficeMap = Map<String, dynamic>.from(found as Map);
                        });
                      }
                    },
                    fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                      return TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Search / select office'),
                        validator: (_) {
                          if (!_isValidOfficeSelected(offices)) return 'Please select an office';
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
                            child: ListView(
                              padding: const EdgeInsets.all(8.0),
                              shrinkWrap: true,
                              children: options.map((opt) {
                                return ListTile(
                                  title: Text(opt),
                                  onTap: () => onSelected(opt),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Tower & Level
                  Row(children: [
                    Expanded(
                      child: TextFormField(
                        controller: _towerController,
                        decoration: const InputDecoration(labelText: 'Tower (Optional)', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _levelController,
                        decoration: const InputDecoration(labelText: 'Level (Optional)', border: OutlineInputBorder()),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),

                  // Action Buttons - match user_management_screen.dart style
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isProcessing
                              ? null
                              : () async {
                                  if (!_formKey.currentState!.validate()) return;
                                  if (!_isValidOfficeSelected(offices)) {
                                    Helpers.showErrorSnackBar(context, 'Please select an office');
                                    return;
                                  }
                                  setState(() => _isProcessing = true);
                                  await _saveTeamFromDialog(isEditing: isEditing);
                                  setState(() => _isProcessing = false);
                                  if (mounted) Navigator.of(ctx).pop();
                                },
                          style: elevatedStyle,
                          child: Text(isEditing ? 'Update Team' : 'Save Team'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isProcessing ? null : () => Navigator.of(ctx).pop(),
                          style: outlinedStyle,
                          child: const Text('Cancel', style: TextStyle(color: Colors.black87)),
                        ),
                      ),
                    ],
                  ),

                  if (_isProcessing) const SizedBox(height: 12),
                  if (_isProcessing) const CircularProgressIndicator(),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }

  bool _isValidOfficeSelected(List<dynamic> offices) {
    if (_selectedOfficeId == null) return false;
    try {
      final found = offices.firstWhere((o) {
        final id = (o['_id'] ?? o['id'] ?? o['work_place'])?.toString();
        return id == _selectedOfficeId;
      });
      return found != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> _saveTeamFromDialog({required bool isEditing}) async {
    final teamService = Provider.of<TeamManagementService>(context, listen: false);

    final noTeam = _generatedTeamNumber ?? int.tryParse(_editingTeamNo ?? '') ?? _generateUnique4DigitTeamNo(teamService.teams);

    final teamData = {
      'no_team': noTeam,
      'work_team': _workTeamController.text,
      'work_place': _selectedOfficeId,
      'tower': _towerController.text.isNotEmpty ? _towerController.text : null,
      'level': _levelController.text.isNotEmpty ? _levelController.text : null,
    };

    // create/update: service returns bool for create/update
    bool success = false;
    try {
      if (isEditing && _editingTeamNo != null) {
        success = await teamService.updateTeam(_editingTeamNo!, teamData);
      } else {
        success = await teamService.createTeam(teamData);
      }
    } catch (e) {
      if (kDebugMode) print('Error saving team: $e');
      success = false;
    }

    if (success && mounted) {
      Helpers.showSuccessSnackBar(context, isEditing ? 'Team updated successfully' : 'Team created successfully');
    } else if (mounted) {
      Helpers.showErrorSnackBar(context, 'Failed to save team');
    }
  }

  int _generateUnique4DigitTeamNo(List<dynamic> teams) {
    final used = <int>{};
    for (var t in teams) {
      try {
        final n = t['no_team'];
        if (n != null) {
          used.add(int.tryParse(n.toString()) ?? (n is int ? n : -1));
        }
      } catch (_) {}
    }

    final rand = Random();
    for (int i = 0; i < 200; i++) {
      final num = rand.nextInt(9000) + 1000;
      if (!used.contains(num)) return num;
    }
    for (int n = 1000; n <= 9999; n++) {
      if (!used.contains(n)) return n;
    }
    return 9999;
  }

  Future<void> _deleteTeam(Map<String, dynamic> team, TeamManagementService? teamService) async {
    if (teamService == null) {
      Helpers.showErrorSnackBar(context, 'Team service not available');
      return;
    }

    final confirmed = await Helpers.showConfirmationDialog(
      context,
      title: 'Delete Team',
      message: 'Are you sure you want to delete ${team['work_team']}?',
      confirmText: 'Delete',
    );

    if (!confirmed) return;

    // Accept either bool (old) or Map<String,dynamic> (new)
    final dynamic result = await teamService.deleteTeam(team['no_team'].toString());

    bool success = false;
    String message = 'Failed to delete team';
    int status = 0;

    if (result is bool) {
      success = result;
      message = success ? 'Team deleted successfully' : 'Failed to delete team';
    } else if (result is Map<String, dynamic>) {
      success = result['success'] == true;
      message = result['message']?.toString() ?? (success ? 'Team deleted successfully' : 'Failed to delete team');
      status = result['status'] ?? 0;
    } else {
      if (kDebugMode) print('Unexpected deleteTeam result type: ${result.runtimeType}');
    }

    if (success && mounted) {
      Helpers.showSuccessSnackBar(context, message);
    } else if (mounted) {
      if (status == 404) {
        Helpers.showErrorSnackBar(context, 'Team not found (already deleted).');
      } else {
        Helpers.showErrorSnackBar(context, 'Failed to delete team: $message');
      }
    }
  }

  @override
  void dispose() {
    _workTeamController.dispose();
    _towerController.dispose();
    _levelController.dispose();
    super.dispose();
  }
}

class TeamListItem extends StatelessWidget {
  final Map<String, dynamic> team;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TeamListItem({super.key, required this.team, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final officeName = (team['office_details'] != null && team['office_details'] is Map)
        ? (team['office_details']['work_place'] ?? team['office_details']['name'] ?? '')
        : (team['work_place']?.toString() ?? 'No Location');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: AppColors.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(Icons.groups, color: AppColors.primaryColor),
        ),
        title: Text(team['work_team'] ?? 'Unnamed Team', style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('No: ${team['no_team']}'),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 6, children: [
            Chip(label: Text(officeName, style: const TextStyle(fontSize: 12)), backgroundColor: Colors.blue.withOpacity(0.1)),
            if (team['tower'] != null && team['tower'].toString().isNotEmpty)
              Chip(label: Text('Tower: ${team['tower']}', style: const TextStyle(fontSize: 12)), backgroundColor: Colors.green.withOpacity(0.1)),
            if (team['level'] != null && team['level'].toString().isNotEmpty)
              Chip(label: Text('Level: ${team['level']}', style: const TextStyle(fontSize: 12)), backgroundColor: Colors.orange.withOpacity(0.1)),
          ]),
        ]),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: onEdit),
          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
        ]),
      ),
    );
  }
}
