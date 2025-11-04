import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ServiceAreaAdminPage extends StatefulWidget {
  const ServiceAreaAdminPage({Key? key}) : super(key: key);

  @override
  State<ServiceAreaAdminPage> createState() => _ServiceAreaAdminPageState();
}

class _ServiceAreaAdminPageState extends State<ServiceAreaAdminPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();
  final TextEditingController _radiusController = TextEditingController();

  bool _isAdding = false;
  List<Map<String, dynamic>> _existingAreas = [];

  @override
  void initState() {
    super.initState();
    _loadExistingAreas();
    _latController.text = '10.9765';
    _lngController.text = '76.2215';
    _radiusController.text = '5.0';
  }

  Future<void> _loadExistingAreas() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('service_areas')
          .get();

      setState(() {
        _existingAreas = snapshot.docs.map((doc) {
          final data = doc.data();
          final centerPoint = data['centerPoint'] as GeoPoint?;

          return {
            'id': doc.id,
            'name': data['displayName'] ?? 'No Name',
            'radius': (data['radiusKm'] ?? 0.0).toString(),
            'lat': centerPoint?.latitude ?? 0.0,
            'lng': centerPoint?.longitude ?? 0.0,
            'isActive': data['isActive'] ?? false,
          };
        }).toList();
      });
    } catch (e) {
      _showToast('Error loading areas: $e');
    }
  }

  Future<void> _addServiceArea() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isAdding = true);

    try {
      final name = _nameController.text.trim();
      final lat = double.parse(_latController.text);
      final lng = double.parse(_lngController.text);
      final radius = double.parse(_radiusController.text);

      // Create center point
      final centerPoint = GeoPoint(lat, lng);

      await FirebaseFirestore.instance.collection('service_areas').add({
        'displayName': name,
        'isActive': true,
        'radiusKm': radius,
        'centerPoint': centerPoint,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _showToast('✅ $name added successfully!');

      _nameController.clear();
      _radiusController.text = '5.0';

      // Reload existing areas
      await _loadExistingAreas();

    } catch (e) {
      _showToast('❌ Error: $e');
    } finally {
      setState(() => _isAdding = false);
    }
  }

  Future<void> _toggleAreaStatus(String areaId, String areaName, bool currentStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('service_areas')
          .doc(areaId)
          .update({
        'isActive': !currentStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _showToast('${!currentStatus ? '✅' : '⏸️'} $areaName ${!currentStatus ? 'activated' : 'paused'}');
      await _loadExistingAreas();
    } catch (e) {
      _showToast('❌ Error updating: $e');
    }
  }

  Future<void> _deleteArea(String areaId, String areaName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Service Area?'),
        content: Text('Are you sure you want to delete "$areaName"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('service_areas')
            .doc(areaId)
            .delete();

        _showToast('🗑️ $areaName deleted');
        await _loadExistingAreas();
      } catch (e) {
        _showToast('❌ Error deleting: $e');
      }
    }
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.grey[800],
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Add New Area Form
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Add New Service Area',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Area Name*',
                          border: OutlineInputBorder(),
                          hintText: 'E.g., Perinthalmanna',
                        ),
                        validator: (value) => value!.isEmpty ? 'Enter area name' : null,
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _latController,
                              decoration: InputDecoration(
                                labelText: 'Latitude*',
                                border: OutlineInputBorder(),
                                hintText: '10.9765',
                              ),
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              validator: (value) {
                                if (value!.isEmpty) return 'Enter latitude';
                                if (double.tryParse(value) == null) return 'Enter valid number';
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _lngController,
                              decoration: InputDecoration(
                                labelText: 'Longitude*',
                                border: OutlineInputBorder(),
                                hintText: '76.2215',
                              ),
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              validator: (value) {
                                if (value!.isEmpty) return 'Enter longitude';
                                if (double.tryParse(value) == null) return 'Enter valid number';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      TextFormField(
                        controller: _radiusController,
                        decoration: InputDecoration(
                          labelText: 'Radius (km)*',
                          border: OutlineInputBorder(),
                          hintText: '5.0',
                        ),
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value!.isEmpty) return 'Enter radius';
                          if (double.tryParse(value) == null) return 'Enter valid number';
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _isAdding ? null : _addServiceArea,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _isAdding
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text('Add Service Area', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            // Existing Areas List
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Existing Service Areas (${_existingAreas.length})',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Expanded(
                    child: _existingAreas.isEmpty
                        ? Center(child: Text('No service areas added yet'))
                        : ListView.builder(
                      itemCount: _existingAreas.length,
                      itemBuilder: (context, index) {
                        final area = _existingAreas[index];
                        final isActive = area['isActive'] as bool;

                        return Card(
                          margin: EdgeInsets.only(bottom: 8),
                          color: isActive ? null : Colors.grey[100],
                          child: ListTile(
                            title: Row(
                              children: [
                                Text(area['name']),
                                SizedBox(width: 8),
                                if (!isActive)
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Paused',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Text(
                              'Radius: ${area['radius']}km • ${area['lat'].toStringAsFixed(6)}, ${area['lng'].toStringAsFixed(6)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    isActive ? Icons.pause : Icons.play_arrow,
                                    color: isActive ? Colors.orange : Colors.green,
                                  ),
                                  onPressed: () => _toggleAreaStatus(
                                      area['id'], area['name'], isActive),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteArea(area['id'], area['name']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _radiusController.dispose();
    super.dispose();
  }
}