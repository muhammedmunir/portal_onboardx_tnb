import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_onboardx/services/canteen_management_service.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:portal_onboardx/utils/helpers.dart';

class CanteenManagementScreen extends StatefulWidget {
  const CanteenManagementScreen({super.key});

  @override
  State<CanteenManagementScreen> createState() => _CanteenManagementScreenState();
}

class _CanteenManagementScreenState extends State<CanteenManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _officeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _openingTimeController = TextEditingController();
  final _closingTimeController = TextEditingController();
  
  bool _isEditing = false;
  String? _editingCanteenId;

  @override
  void initState() {
    super.initState();
    // Load canteens when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = Provider.of<CanteenManagementService>(context, listen: false);
      service.loadCanteens();
    });
  }

  @override
  Widget build(BuildContext context) {
    final canteenService = Provider.of<CanteenManagementService>(context);
    final canteens = canteenService.canteens;

    // Calculate statistics
    final totalCanteens = canteens.length;
    final openCanteens = canteens.where((canteen) => canteen['status'] == 'open').length;
    final closedCanteens = totalCanteens - openCanteens;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.restaurant, color: AppColors.primaryColor, size: 24),
                  const SizedBox(width: 12),
                  const Text(
                    'Canteen Management',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isEditing = false;
                        _editingCanteenId = null;
                        _resetForm();
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Canteen'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Statistics Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Canteens',
                  totalCanteens.toString(),
                  Colors.blue,
                  Icons.restaurant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Open Now',
                  openCanteens.toString(),
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Closed Now',
                  closedCanteens.toString(),
                  Colors.orange,
                  Icons.cancel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Add/Edit Canteen Form
          if (_isEditing || _editingCanteenId != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Edit Canteen' : 'Add New Canteen',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Canteen Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Canteen Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.restaurant),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter canteen name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Office
                      TextFormField(
                        controller: _officeController,
                        decoration: const InputDecoration(
                          labelText: 'Office ID/Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.business),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter office';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description (Optional)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),

                      // Opening and Closing Time
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _openingTimeController,
                              decoration: const InputDecoration(
                                labelText: 'Opening Time (HH:MM)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.access_time),
                                hintText: '08:00',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter opening time';
                                }
                                if (!_isValidTimeFormat(value)) {
                                  return 'Please use HH:MM format (e.g., 08:00)';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _closingTimeController,
                              decoration: const InputDecoration(
                                labelText: 'Closing Time (HH:MM)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.access_time),
                                hintText: '17:00',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter closing time';
                                }
                                if (!_isValidTimeFormat(value)) {
                                  return 'Please use HH:MM format (e.g., 17:00)';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Use 24-hour format (e.g., 08:00, 17:30)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),

                      // Action Buttons
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _saveCanteen(canteenService),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: Text(_isEditing ? 'Update Canteen' : 'Save Canteen'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _isEditing = false;
                                  _editingCanteenId = null;
                                  _resetForm();
                                });
                              },
                              child: const Text('Cancel'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Canteens List
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // List Header
                    Row(
                      children: [
                        const Text(
                          'Canteens',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (canteenService.isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Chip(
                            label: Text('Total: $totalCanteens'),
                            backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Canteens List
                    Expanded(
                      child: canteenService.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : canteens.isEmpty
                              ? const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.restaurant_outlined, size: 48, color: Colors.grey),
                                      SizedBox(height: 8),
                                      Text(
                                        'No canteens found',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: canteens.length,
                                  itemBuilder: (context, index) {
                                    final canteen = canteens[index];
                                    return CanteenListItem(
                                      canteen: canteen,
                                      onEdit: () => _editCanteen(canteen),
                                      onDelete: () => _deleteCanteen(canteen, canteenService),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isValidTimeFormat(String time) {
    final timeRegex = RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$');
    return timeRegex.hasMatch(time);
  }

  void _resetForm() {
    _nameController.clear();
    _officeController.clear();
    _descriptionController.clear();
    _openingTimeController.clear();
    _closingTimeController.clear();
  }

  void _editCanteen(Map<String, dynamic> canteen) {
    setState(() {
      _isEditing = true;
      _editingCanteenId = canteen['_id'];
      _nameController.text = canteen['name'] ?? '';
      _officeController.text = canteen['office'] ?? '';
      _descriptionController.text = canteen['description'] ?? '';
      _openingTimeController.text = canteen['opening_time'] ?? '';
      _closingTimeController.text = canteen['closing_time'] ?? '';
    });
  }

  Future<void> _saveCanteen(CanteenManagementService canteenService) async {
    if (_formKey.currentState!.validate()) {
      final canteenData = {
        'name': _nameController.text,
        'office': _officeController.text,
        'description': _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
        'opening_time': _openingTimeController.text,
        'closing_time': _closingTimeController.text,
      };

      bool success;
      if (_isEditing) {
        success = await canteenService.updateCanteen(_editingCanteenId!, canteenData);
      } else {
        success = await canteenService.createCanteen(canteenData);
      }

      if (success && mounted) {
        Helpers.showSuccessSnackBar(
          context, 
          _isEditing ? 'Canteen updated successfully' : 'Canteen created successfully'
        );
        setState(() {
          _isEditing = false;
          _editingCanteenId = null;
          _resetForm();
        });
      } else if (mounted) {
        Helpers.showErrorSnackBar(context, 'Failed to save canteen');
      }
    }
  }

  Future<void> _deleteCanteen(Map<String, dynamic> canteen, CanteenManagementService canteenService) async {
    final confirmed = await Helpers.showConfirmationDialog(
      context,
      title: 'Delete Canteen',
      message: 'Are you sure you want to delete ${canteen['name']}?',
      confirmText: 'Delete',
    );

    if (confirmed) {
      final success = await canteenService.deleteCanteen(canteen['_id']);
      if (success && mounted) {
        Helpers.showSuccessSnackBar(context, 'Canteen deleted successfully');
      } else if (mounted) {
        Helpers.showErrorSnackBar(context, 'Failed to delete canteen');
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _officeController.dispose();
    _descriptionController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    super.dispose();
  }
}

class CanteenListItem extends StatelessWidget {
  final Map<String, dynamic> canteen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CanteenListItem({
    super.key,
    required this.canteen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = canteen['status'] == 'open';
    final openingTime = canteen['opening_time'] ?? 'N/A';
    final closingTime = canteen['closing_time'] ?? 'N/A';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isOpen ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.restaurant,
            color: isOpen ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          canteen['name'] ?? 'Unnamed Canteen',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Office: ${canteen['office']}'),
            if (canteen['description'] != null) Text(canteen['description']!),
            const SizedBox(height: 2),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text(
                    isOpen ? 'Open' : 'Closed',
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: isOpen ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                Chip(
                  label: Text(
                    '$openingTime - $closingTime',
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: Colors.blue.withOpacity(0.1),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}