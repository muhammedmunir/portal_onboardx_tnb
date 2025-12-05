import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_onboardx/services/parking_management_service.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:portal_onboardx/utils/helpers.dart';

class ParkingManagementScreen extends StatefulWidget {
  const ParkingManagementScreen({super.key});

  @override
  State<ParkingManagementScreen> createState() => _ParkingManagementScreenState();
}

class _ParkingManagementScreenState extends State<ParkingManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _officeController = TextEditingController();
  final _zoneController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  
  String _selectedType = 'car';
  bool _isPaid = false;
  bool _isEditing = false;
  String? _editingParkingId;

  @override
  void initState() {
    super.initState();
    // Load parking spots when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = Provider.of<ParkingManagementService>(context, listen: false);
      service.loadParkingSpots();
    });
  }

  @override
  Widget build(BuildContext context) {
    final parkingService = Provider.of<ParkingManagementService>(context);
    final parkingSpots = parkingService.parkingSpots;

    // Calculate statistics
    final totalSpots = parkingSpots.length;
    final carSpots = parkingSpots.where((spot) => spot['type'] == 'car').length;
    final motorSpots = parkingSpots.where((spot) => spot['type'] == 'motor').length;
    final paidSpots = parkingSpots.where((spot) => spot['is_paid'] == true).length;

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
                  const Icon(Icons.local_parking, color: AppColors.primaryColor, size: 24),
                  const SizedBox(width: 12),
                  const Text(
                    'Parking Management',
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
                        _editingParkingId = null;
                        _resetForm();
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Parking'),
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
                  'Total Spots',
                  totalSpots.toString(),
                  Colors.blue,
                  Icons.local_parking,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Car Spots',
                  carSpots.toString(),
                  Colors.green,
                  Icons.directions_car,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Motor Spots',
                  motorSpots.toString(),
                  Colors.orange,
                  Icons.motorcycle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Paid Spots',
                  paidSpots.toString(),
                  Colors.purple,
                  Icons.attach_money,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(), // Empty for alignment
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(), // Empty for alignment
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Add/Edit Parking Form
          if (_isEditing || _editingParkingId != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Edit Parking Spot' : 'Add New Parking Spot',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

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

                      // Type Selection
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Vehicle Type',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.directions_car),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'car', child: Text('Car')),
                          DropdownMenuItem(value: 'motor', child: Text('Motorcycle')),
                        ],
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedType = newValue!;
                          });
                        },
                      ),
                      const SizedBox(height: 12),

                      // Zone
                      TextFormField(
                        controller: _zoneController,
                        decoration: const InputDecoration(
                          labelText: 'Zone',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter zone';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Paid Checkbox
                      CheckboxListTile(
                        title: const Text('Paid Parking'),
                        value: _isPaid,
                        onChanged: (bool? value) {
                          setState(() {
                            _isPaid = value ?? false;
                          });
                        },
                        secondary: const Icon(Icons.attach_money),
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
                              onPressed: () => _saveParking(parkingService),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: Text(_isEditing ? 'Update Parking' : 'Save Parking'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _isEditing = false;
                                  _editingParkingId = null;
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

          // Parking Spots List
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
                          'Parking Spots',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (parkingService.isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Chip(
                            label: Text('Total: $totalSpots'),
                            backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Parking Spots List
                    Expanded(
                      child: parkingService.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : parkingSpots.isEmpty
                              ? const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.local_parking_outlined, size: 48, color: Colors.grey),
                                      SizedBox(height: 8),
                                      Text(
                                        'No parking spots found',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: parkingSpots.length,
                                  itemBuilder: (context, index) {
                                    final spot = parkingSpots[index];
                                    return ParkingSpotListItem(
                                      spot: spot,
                                      onEdit: () => _editParking(spot),
                                      onDelete: () => _deleteParking(spot, parkingService),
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
    _officeController.clear();
    _zoneController.clear();
    _latController.clear();
    _lngController.clear();
    _selectedType = 'car';
    _isPaid = false;
  }

  void _editParking(Map<String, dynamic> spot) {
    setState(() {
      _isEditing = true;
      _editingParkingId = spot['_id'];
      _officeController.text = spot['office'] ?? '';
      _selectedType = spot['type'] ?? 'car';
      _zoneController.text = spot['zone'] ?? '';
      _isPaid = spot['is_paid'] ?? false;
      _latController.text = spot['lat']?.toString() ?? '';
      _lngController.text = spot['lng']?.toString() ?? '';
    });
  }

  Future<void> _saveParking(ParkingManagementService parkingService) async {
    if (_formKey.currentState!.validate()) {
      final parkingData = {
        'office': _officeController.text,
        'type': _selectedType,
        'zone': _zoneController.text,
        'is_paid': _isPaid,
        'lat': double.parse(_latController.text),
        'lng': double.parse(_lngController.text),
      };

      bool success;
      if (_isEditing) {
        success = await parkingService.updateParkingSpot(_editingParkingId!, parkingData);
      } else {
        success = await parkingService.createParkingSpot(parkingData);
      }

      if (success && mounted) {
        Helpers.showSuccessSnackBar(
          context, 
          _isEditing ? 'Parking spot updated successfully' : 'Parking spot created successfully'
        );
        setState(() {
          _isEditing = false;
          _editingParkingId = null;
          _resetForm();
        });
      } else if (mounted) {
        Helpers.showErrorSnackBar(context, 'Failed to save parking spot');
      }
    }
  }

  Future<void> _deleteParking(Map<String, dynamic> spot, ParkingManagementService parkingService) async {
    final confirmed = await Helpers.showConfirmationDialog(
      context,
      title: 'Delete Parking Spot',
      message: 'Are you sure you want to delete this parking spot in zone ${spot['zone']}?',
      confirmText: 'Delete',
    );

    if (confirmed) {
      final success = await parkingService.deleteParkingSpot(spot['_id']);
      if (success && mounted) {
        Helpers.showSuccessSnackBar(context, 'Parking spot deleted successfully');
      } else if (mounted) {
        Helpers.showErrorSnackBar(context, 'Failed to delete parking spot');
      }
    }
  }

  @override
  void dispose() {
    _officeController.dispose();
    _zoneController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }
}

class ParkingSpotListItem extends StatelessWidget {
  final Map<String, dynamic> spot;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ParkingSpotListItem({
    super.key,
    required this.spot,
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
            color: _getTypeColor(spot['type']).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            spot['type'] == 'car' ? Icons.directions_car : Icons.motorcycle,
            color: _getTypeColor(spot['type']),
          ),
        ),
        title: Text(
          'Zone: ${spot['zone']}',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Office: ${spot['office']}'),
            const SizedBox(height: 2),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text(
                    spot['type'] == 'car' ? 'Car' : 'Motorcycle',
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: _getTypeColor(spot['type']).withOpacity(0.1),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                Chip(
                  label: Text(
                    spot['is_paid'] ? 'Paid' : 'Free',
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: spot['is_paid'] ? Colors.orange.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                if (spot['lat'] != null && spot['lng'] != null)
                  Chip(
                    label: const Text(
                      'Located',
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

  Color _getTypeColor(String type) {
    return type == 'car' ? Colors.blue : Colors.orange;
  }
}