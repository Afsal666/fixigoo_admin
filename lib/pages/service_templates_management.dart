import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_models.dart';
import '../services/storage_service.dart';

class AdminServicePage extends ConsumerStatefulWidget {
  const AdminServicePage({super.key});

  @override
  ConsumerState<AdminServicePage> createState() => _AdminServicesPageState();
}

class _AdminServicesPageState extends ConsumerState<AdminServicePage> {
  final _formKey = GlobalKey<FormState>();
  final serviceNameController = TextEditingController();
  final serviceTypeController = TextEditingController(text: 'package');
  final includedServicesController = TextEditingController();
  bool _isLoading = false;
  bool _isRefreshing = false;

  Uint8List? _selectedSvgBytes;
  bool _isUploadingSvg = false;
  Uint8List? _editSelectedSvgBytes;
  Service1? _currentEditingService;
  final StorageService _storageService = StorageService(FirebaseStorage.instance);

  final List<String> _serviceTypes = ['package', 'wage'];

  static const String _lastRefreshKey = 'last_services_refresh';
  static const String _servicesDataKey = 'cached_services_data';

  final editNameController = TextEditingController();
  final editTypeController = TextEditingController();
  final editIncludedServicesController = TextEditingController();
  bool isPackageService = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    serviceNameController.dispose();
    serviceTypeController.dispose();
    includedServicesController.dispose();
    editNameController.dispose();
    editTypeController.dispose();
    editIncludedServicesController.dispose();
    _editSelectedSvgBytes = null;
    _currentEditingService = null;
    super.dispose();
  }




  Future<void> _saveToCache(List<Service1> services) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().toIso8601String();

      // Convert services to JSON list
      final servicesJsonList = services.map((service) => service.toJson()).toList();

      // Convert to JSON string
      final servicesJsonString = json.encode({
        'lastRefresh': now,
        'services': servicesJsonList,
      });

      await prefs.setString(_lastRefreshKey, now);
      await prefs.setString(_servicesDataKey, servicesJsonString);

      print('💾 Data cached successfully at $now');
      print('📊 Cached ${services.length} services');
    } catch (e) {
      print('❌ Error saving to cache: $e');
    }
  }

  Future<List<Service1>?> _getCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_servicesDataKey);

      if (cachedData != null) {
        print('📱 Loading data from cache');

        final decodedData = json.decode(cachedData);
        final servicesList = decodedData['services'] as List;

        final services = servicesList.map((serviceJson) {
          return Service1.fromJson(serviceJson);
        }).toList();

        print('✅ Loaded ${services.length} services from cache');
        return services;
      }
      return null;
    } catch (e) {
      print('❌ Error getting cached data: $e');
      return null;
    }
  }


  Future<void> _refreshServices() async {
    setState(() => _isRefreshing = true);

    try {
      await Future.delayed(const Duration(seconds: 1));
      setState(() {});

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastRefreshKey, DateTime.now().toIso8601String());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Services refreshed successfully!'),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Error refreshing: $e')),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  Future<void> _pickSvgFile({void Function(void Function())? customSetState, bool isEdit = false}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['svg'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.bytes != null) {
        final bytes = result.files.single.bytes!;
        final fileName = result.files.single.name;

        // Use the provided state setter if available, else default setState
        final stateSetter = customSetState ?? setState;

        stateSetter(() {
          if (isEdit) {
            _editSelectedSvgBytes = bytes;
          } else {
            _selectedSvgBytes = bytes;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text('SVG selected: $fileName')),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text('Error picking SVG: $e')),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _addService() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;
      final serviceName = serviceNameController.text.trim();
      final serviceType = serviceTypeController.text;

      String? svgIconUrl;

      if (_selectedSvgBytes != null) {
        setState(() => _isUploadingSvg = true);
        svgIconUrl = await _storageService.uploadBytes(
          path: 'service_icons/${serviceName.toLowerCase().replaceAll(' ', '_')}_icon.svg',
          data: _selectedSvgBytes!,
          contentType: 'image/svg+xml',
        );
        setState(() => _isUploadingSvg = false);
        print('✅ SVG uploaded: $svgIconUrl');
      }

      // 🆕 Create Service object with local timestamp first
      List<String>? includedServices;
      if (serviceType == 'package') {
        final includedServicesText = includedServicesController.text.trim();
        if (includedServicesText.isEmpty) {
          throw Exception('Package services must have included services');
        }
        includedServices = includedServicesText
            .split('\n')
            .where((service) => service.trim().isNotEmpty)
            .map((service) => service.trim())
            .toList();
      }

      final now = Timestamp.now();

      final newService = Service1(
        name: serviceName,
        serviceType: serviceType,
        svgIconUrl: svgIconUrl,
        isActive: true,
        includedServices: includedServices,
        createdAt: now,
        updatedAt: now,
      );

      print('🔄 Adding service to Firestore: ${newService.name}');

      await firestore.collection('services').add(newService.toMap());

      print('✅ Service added successfully!');

      // Clear form
      serviceNameController.clear();
      includedServicesController.clear();
      serviceTypeController.text = 'package';
      _selectedSvgBytes = null;

      // Clear cache since data changed
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_servicesDataKey);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Service added successfully!'),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }

    } catch (e) {
      print('❌ Error adding service: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Error adding service: $e')),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }


  void _editService(Service1 service) {
    editNameController.text = service.name;
    editTypeController.text = service.serviceType;
    isPackageService = service.serviceType == 'package';


    if (isPackageService) {
      editIncludedServicesController.text = service.includedServices?.join('\n') ?? '';
    } else {
      editIncludedServicesController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.edit, color: Colors.blue.shade700),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Edit Service',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      TextFormField(
                        controller: serviceNameController,
                        decoration: InputDecoration(
                          labelText: 'Service Name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField(
                        value: editTypeController.text,
                        decoration: InputDecoration(
                          labelText: 'Service Type',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        items: _serviceTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type == 'package' ? 'Package Service' : 'Wage Service'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            editTypeController.text = value!;
                            isPackageService = value == 'package';
                          });
                        },
                      ),

                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.image, color: Colors.blue.shade700, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Service Icon',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            if (service.svgIconUrl != null && service.svgIconUrl!.isNotEmpty)
                              Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: Colors.blue.shade200),
                                    ),
                                    child: Column(
                                      children: [
                                        const Text(
                                          'Current Icon',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                            color: Colors.blue,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          width: 60,
                                          height: 60,
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: SvgPicture.network(
                                            service.svgIconUrl!,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),

                            Text(
                              'Change Icon (Optional)',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 8),

                            if (_editSelectedSvgBytes != null)
                              Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.green.shade200),
                                ),
                                child: Column(
                                  children: [
                                    // Preview of new SVG
                                    Container(
                                      width: 50,
                                      height: 50,
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.green.shade300),
                                      ),
                                      child: SvgPicture.memory(
                                        _editSelectedSvgBytes!,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.green.shade700, size: 16),
                                        const SizedBox(width: 8),
                                        const Expanded(
                                          child: Text(
                                            'New SVG selected',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.close, size: 16, color: Colors.red.shade600),
                                          onPressed: () {
                                            setDialogState(() {
                                              _editSelectedSvgBytes = null;
                                            });
                                          },
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _pickSvgFile(
                                  customSetState: setDialogState,
                                  isEdit: true
                                ),
                                icon: const Icon(Icons.upload_file, size: 18),
                                label: const Text('Upload New SVG'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),
                            Text(
                              'Upload a new SVG icon to replace the current one',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (isPackageService) ...[
                        const SizedBox(height: 20),
                        const Text(
                          'Included Services',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: editIncludedServicesController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            hintText: 'Service 1\nService 2\nService 3',
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          maxLines: 5,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Enter each service on a new line',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),

                      // 🆕 Show loading state for SVG upload
                      if (_isUploadingSvg)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Uploading new icon...',
                                style: TextStyle(
                                  color: Colors.blue.shade700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              _editSelectedSvgBytes = null;
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Cancel',
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed:
                            _isUploadingSvg ? null : () {
                            _updateService(service.id!);
                            Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Save Changes'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }


  Future<void> _updateService(String serviceId) async {
    try {
      setState(() => _isUploadingSvg = true);

      final firestore = FirebaseFirestore.instance;
      final serviceName = editNameController.text.trim();
      final serviceType = editTypeController.text;

      String? svgIconUrl;

      if (_editSelectedSvgBytes != null) {
        svgIconUrl = await _storageService.uploadBytes(
          path: 'service_icons/${serviceName.toLowerCase().replaceAll(' ', '_')}_icon.svg',
          data: _editSelectedSvgBytes!,
          contentType: 'image/svg+xml',
        );
        print('✅ New SVG uploaded: $svgIconUrl');
      }

      // 🆕 Create update data
      final serviceData = <String, dynamic>{
        'name': serviceName,
        'serviceType': serviceType,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // 🆕 Include SVG URL if a new one was uploaded
      if (_editSelectedSvgBytes != null) {
        serviceData['svgIconUrl'] = svgIconUrl;
      }

      if (serviceType == 'package') {
        final includedServices = editIncludedServicesController.text
            .split('\n')
            .where((service) => service.trim().isNotEmpty)
            .map((service) => service.trim())
            .toList();

        serviceData['includedServices'] = includedServices;
      } else {
        serviceData['includedServices'] = FieldValue.delete();
      }

      await firestore.collection('services').doc(serviceId).update(serviceData);

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_servicesDataKey);

      // 🆕 Clear edit state
      _editSelectedSvgBytes = null;
      _currentEditingService = null;

      Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Service updated successfully!'),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Error updating service: $e')),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      setState(() => _isUploadingSvg = false);
    }
  }


  Widget _buildServiceIcon(Service1 service) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: (service.svgIconUrl != null && service.svgIconUrl!.isNotEmpty)
            ? SvgPicture.network(
          service.svgIconUrl!,
          width: 32,
          height: 32,
          fit: BoxFit.scaleDown,
          placeholderBuilder: (context) => Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.blue.shade700,
              ),
            ),
          ),
        )
            : Padding(
          padding: const EdgeInsets.all(12.0),
          child: Icon(
            Icons.hourglass_empty_rounded,
            color: Colors.blue.shade700,
            size: 28,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        // title: const Text(
        //   'Manage Services',
        //   style: TextStyle(fontWeight: FontWeight.w600),
        // ),
        // backgroundColor: Colors.blue.shade700,
        // foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: _isRefreshing
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
                  : const Icon(Icons.refresh_rounded),
              onPressed: _isRefreshing ? null : _refreshServices,
              tooltip: 'Refresh Services',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.add_circle, color: Colors.blue.shade700),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Add New Service',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Service Name
                        TextFormField(
                          controller: serviceNameController,
                          decoration: InputDecoration(
                            labelText: 'Service Name',
                            hintText: 'e.g., Cleaning Services, Beauty & Makeup',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.business_center),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter service name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Service Type
                        DropdownButtonFormField(
                          value: serviceTypeController.text,
                          decoration: InputDecoration(
                            labelText: 'Service Type',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.category),
                          ),
                          items: _serviceTypes.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Row(
                                children: [
                                  Icon(
                                    type == 'package' ? Icons.inventory_2 : Icons.payments,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(type == 'package' ? 'Package Service' : 'Wage Service'),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              serviceTypeController.text = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // SVG Upload Section (same as before)
                        // SVG Upload Section with Preview
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.image, color: Colors.blue.shade700, size: 20),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Service Icon (SVG)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // 🆕 SVG Preview Section
                              if (_selectedSvgBytes != null) ...[
                                Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.green.shade200),
                                  ),
                                  child: Column(
                                    children: [
                                      // Preview Title
                                      Row(
                                        children: [
                                          Icon(Icons.visibility, color: Colors.green.shade700, size: 18),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'SVG Preview',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // SVG Preview Container
                                      Container(
                                        width: 80,
                                        height: 80,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.green.shade200),
                                        ),
                                        child: SvgPicture.memory(
                                          _selectedSvgBytes!,
                                          fit: BoxFit.contain,
                                          placeholderBuilder: (context) => Center(
                                            child: SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.green.shade700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // File Info & Remove Button
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'SVG icon selected - Ready to upload',
                                              style: TextStyle(
                                                color: Colors.green.shade700,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.close, size: 18, color: Colors.red.shade600),
                                            onPressed: () {
                                              setState(() {
                                                _selectedSvgBytes = null;
                                              });
                                            },
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            tooltip: 'Remove SVG',
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              // Upload Button
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _pickSvgFile,
                                  icon: const Icon(Icons.upload_file),
                                  label: const Text('Pick SVG File'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),

                              if (_isUploadingSvg)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Row(
                                    children: [
                                      const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Uploading SVG...',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Upload an SVG icon for this service (optional)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Included Services (Only for package services)
                        if (serviceTypeController.text == 'package') ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.list_alt, color: Colors.amber.shade800, size: 20),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Included Services',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: includedServicesController,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    hintText: 'Full Home Deep Cleaning\nKitchen Deep Cleaning\nBathroom Deep Cleaning',
                                    alignLabelWithHint: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                  ),
                                  maxLines: 5,
                                  validator: (value) {
                                    if (serviceTypeController.text == 'package' &&
                                        (value == null || value.trim().isEmpty)) {
                                      return 'Please enter included services';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Enter each service on a new line. Partners will select from these when creating packages.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),

                        // Add Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: (_isLoading || _isUploadingSvg) ? null : _addService,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: (_isLoading || _isUploadingSvg)
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                                : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline),
                                SizedBox(width: 8),
                                Text(
                                  'Add Service',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Existing Services List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'All Services',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_isRefreshing)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.blue.shade700),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Refreshing...',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _buildServicesList(),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildServicesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('services')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        // 🆕 Show cached data while loading or on error
        if (snapshot.connectionState == ConnectionState.waiting || snapshot.hasError) {
          return FutureBuilder<List<Service1>?>(
            future: _getCachedData(),
            builder: (context, cacheSnapshot) {
              if (cacheSnapshot.connectionState == ConnectionState.waiting) {
                return _buildLoadingState();
              }

              if (cacheSnapshot.hasData && cacheSnapshot.data!.isNotEmpty) {
                final cachedServices = cacheSnapshot.data!;
                print('📱 Displaying ${cachedServices.length} cached services');

                return _buildServicesListView(cachedServices, isCached: true);
              }

              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              return _buildLoadingState();
            },
          );
        }

        // 🆕 Convert documents to Service objects
        final services = snapshot.data!.docs.map((doc) {
          return Service1.fromFirestore(doc);
        }).toList();

        // 🆕 Save to cache when new data is loaded
        if (services.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _saveToCache(services);
          });
        }

        if (services.isEmpty) {
          return _buildEmptyState();
        }

        return _buildServicesListView(services, isCached: false);
      },
    );
  }

  Widget _buildServicesListView(List<Service1> services, {bool isCached = false}) {
    return Column(
      children: [
        if (isCached)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off, color: Colors.orange.shade700, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Showing cached data',
                  style: TextStyle(
                    color: Colors.orange.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _refreshServices,
                  child: Text(
                    'Refresh',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Services list
        RefreshIndicator(
          onRefresh: _refreshServices,
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return _buildServiceItem(service);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildServiceItem(Service1 service) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: service.isActive ? Colors.green.shade100 : Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: _buildServiceIcon(service),
        title: Text(
          service.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: service.serviceType == 'package'
                      ? Colors.blue.shade50
                      : Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      service.serviceType == 'package'
                          ? Icons.inventory_2
                          : Icons.payments,
                      size: 12,
                      color: service.serviceType == 'package'
                          ? Colors.blue.shade700
                          : Colors.purple.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      service.serviceType == 'package' ? 'Package' : 'Wage',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: service.serviceType == 'package'
                            ? Colors.blue.shade700
                            : Colors.purple.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              if (service.svgIconUrl != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.image, size: 12, color: Colors.orange.shade700),
                      const SizedBox(width: 4),
                      Text(
                        'Custom Icon',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              if (service.serviceType == 'package')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.checklist, size: 12, color: Colors.green.shade700),
                      const SizedBox(width: 4),
                      Text(
                        '${service.includedServices?.length ?? 0} services',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: service.isActive ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      service.isActive ? Icons.check_circle : Icons.cancel,
                      size: 12,
                      color: service.isActive ? Colors.green.shade700 : Colors.red.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      service.isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: service.isActive ? Colors.green.shade700 : Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: Icon(Icons.edit_outlined, color: Colors.blue.shade700, size: 20),
                onPressed: () => _editService(service),
                tooltip: 'Edit Service',
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: service.isActive ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: Icon(
                  service.isActive ? Icons.toggle_on : Icons.toggle_off,
                  color: service.isActive ? Colors.green.shade700 : Colors.red.shade700,
                  size: 28,
                ),
                onPressed: () => _toggleService(service.id!, !service.isActive),
                tooltip: service.isActive ? 'Deactivate' : 'Activate',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Loading services...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade300, size: 64),
            const SizedBox(height: 16),
            Text(
              'Error loading services',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _refreshServices,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, color: Colors.grey.shade300, size: 64),
            const SizedBox(height: 16),
            Text(
              'No services added yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first service using the form above',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleService(String serviceId, bool newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('services')
          .doc(serviceId)
          .update({
        'isActive': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Clear cache since data changed
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_servicesDataKey);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  newStatus ? Icons.check_circle : Icons.info,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Text('Service ${newStatus ? 'activated' : 'deactivated'} successfully'),
              ],
            ),
            backgroundColor: newStatus ? Colors.green.shade600 : Colors.orange.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Error updating service: $e')),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }
}