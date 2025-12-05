import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_onboardx/services/office_management_service.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:portal_onboardx/utils/helpers.dart';

class OfficeManagementScreen extends StatefulWidget {
  const OfficeManagementScreen({super.key});

  @override
  State<OfficeManagementScreen> createState() => _OfficeManagementScreenState();
}

class _OfficeManagementScreenState extends State<OfficeManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _workPlaceController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _mapUrlController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  
  bool _isEditing = false;
  String? _editingOfficeId;

  @override
  void initState() {
    super.initState();
    // Load offices when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = Provider.of<OfficeManagementService>(context, listen: false);
      service.loadOffices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final officeService = Provider.of<OfficeManagementService>(context);
    final offices = officeService.offices;

    // Calculate statistics
    final totalOffices = offices.length;
    final officesWithLocation = offices.where((office) => office['lat'] != null && office['lng'] != null).length;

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
                  const Icon(Icons.business, color: AppColors.primaryColor, size: 24),
                  const SizedBox(width: 12),
                  const Text(
                    'Office Management',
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
                        _editingOfficeId = null;
                        _resetForm();
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Office'),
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
                  'Total Offices',
                  totalOffices.toString(),
                  Colors.blue,
                  Icons.business,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'With Location',
                  officesWithLocation.toString(),
                  Colors.green,
                  Icons.location_on,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Active',
                  totalOffices.toString(),
                  Colors.orange,
                  Icons.analytics,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Add/Edit Office Form
          if (_isEditing || _editingOfficeId != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Edit Office' : 'Add New Office',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Work Place
                      TextFormField(
                        controller: _workPlaceController,
                        decoration: const InputDecoration(
                          labelText: 'Work Place Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.business),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter work place name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Address
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // City
                      TextFormField(
                        controller: _cityController,
                        decoration: const InputDecoration(
                          labelText: 'City',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_city),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter city';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Map URL
                      TextFormField(
                        controller: _mapUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Map URL (Optional)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.map),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Latitude & Longitude
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _latController,
                              decoration: const InputDecoration(
                                labelText: 'Latitude',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.gps_fixed),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter latitude';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter valid latitude';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _lngController,
                              decoration: const InputDecoration(
                                labelText: 'Longitude',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.gps_fixed),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter longitude';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter valid longitude';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      // Action Buttons
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _saveOffice(officeService),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: Text(_isEditing ? 'Update Office' : 'Save Office'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _isEditing = false;
                                  _editingOfficeId = null;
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

          // Offices List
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
                          'Offices',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (officeService.isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Chip(
                            label: Text('Total: $totalOffices'),
                            backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Offices List
                    Expanded(
                      child: officeService.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : offices.isEmpty
                              ? const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.business_outlined, size: 48, color: Colors.grey),
                                      SizedBox(height: 8),
                                      Text(
                                        'No offices found',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: offices.length,
                                  itemBuilder: (context, index) {
                                    final office = offices[index];
                                    return OfficeListItem(
                                      office: office,
                                      onEdit: () => _editOffice(office),
                                      onDelete: () => _deleteOffice(office, officeService),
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

  void _resetForm() {
    _workPlaceController.clear();
    _addressController.clear();
    _cityController.clear();
    _mapUrlController.clear();
    _latController.clear();
    _lngController.clear();
  }

  void _editOffice(Map<String, dynamic> office) {
    setState(() {
      _isEditing = true;
      _editingOfficeId = office['_id'];
      _workPlaceController.text = office['work_place'] ?? '';
      _addressController.text = office['address'] ?? '';
      _cityController.text = office['city'] ?? '';
      _mapUrlController.text = office['map_url'] ?? '';
      _latController.text = office['lat']?.toString() ?? '';
      _lngController.text = office['lng']?.toString() ?? '';
    });
  }

  Future<void> _saveOffice(OfficeManagementService officeService) async {
    if (_formKey.currentState!.validate()) {
      final officeData = {
        'work_place': _workPlaceController.text,
        'address': _addressController.text,
        'city': _cityController.text,
        'map_url': _mapUrlController.text.isNotEmpty ? _mapUrlController.text : null,
        'lat': double.parse(_latController.text),
        'lng': double.parse(_lngController.text),
      };

      bool success;
      if (_isEditing) {
        success = await officeService.updateOffice(_editingOfficeId!, officeData);
      } else {
        success = await officeService.createOffice(officeData);
      }

      if (success && mounted) {
        Helpers.showSuccessSnackBar(
          context, 
          _isEditing ? 'Office updated successfully' : 'Office created successfully'
        );
        setState(() {
          _isEditing = false;
          _editingOfficeId = null;
          _resetForm();
        });
      } else if (mounted) {
        Helpers.showErrorSnackBar(context, 'Failed to save office');
      }
    }
  }

  Future<void> _deleteOffice(Map<String, dynamic> office, OfficeManagementService officeService) async {
    final confirmed = await Helpers.showConfirmationDialog(
      context,
      title: 'Delete Office',
      message: 'Are you sure you want to delete ${office['work_place']}?',
      confirmText: 'Delete',
    );

    if (confirmed) {
      final success = await officeService.deleteOffice(office['_id']);
      if (success && mounted) {
        Helpers.showSuccessSnackBar(context, 'Office deleted successfully');
      } else if (mounted) {
        Helpers.showErrorSnackBar(context, 'Failed to delete office');
      }
    }
  }

  @override
  void dispose() {
    _workPlaceController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _mapUrlController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }
}

class OfficeListItem extends StatelessWidget {
  final Map<String, dynamic> office;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const OfficeListItem({
    super.key,
    required this.office,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.business, color: AppColors.primaryColor),
        ),
        title: Text(
          office['work_place'] ?? 'Unnamed Office',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (office['address'] != null) Text(office['address']!),
            if (office['city'] != null) Text(office['city']!),
            const SizedBox(height: 2),
            Wrap(
              spacing: 8,
              children: [
                if (office['lat'] != null && office['lng'] != null)
                  Chip(
                    label: const Text(
                      'Has Location',
                      style: TextStyle(fontSize: 10),
                    ),
                    backgroundColor: Colors.green.withOpacity(0.1),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                if (office['map_url'] != null)
                  Chip(
                    label: const Text(
                      'Has Map',
                      style: TextStyle(fontSize: 10),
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