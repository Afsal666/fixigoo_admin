import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';
import '../providers/controller_providers.dart';
import '../models/admin_models.dart';
import '../services/storage_service.dart';

class SubcategoriesPage extends ConsumerWidget {
  const SubcategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subcategoriesState = ref.watch(subcategoriesControllerProvider);
    final categoriesState = ref.watch(categoriesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Subcategories'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 2,
      ),
      body: subcategoriesState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Error loading subcategories',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.read(subcategoriesControllerProvider.notifier).loadSubcategories(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (subcategories) => subcategories.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.subdirectory_arrow_right,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No subcategories yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your first subcategory to get started',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              )
            : _buildSubcategoriesGrid(context, ref, subcategories, categoriesState),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Subcategory'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }

  Widget _buildSubcategoriesGrid(
    BuildContext context,
    WidgetRef ref,
    List<Subcategory> subcategories,
    AsyncValue<List<Category>> categoriesState,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;
        final crossAxisCount = isMobile ? 1 : 2;
        final childAspectRatio = isMobile ? 1.8 : 2.2;

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: subcategories.length,
          itemBuilder: (context, index) {
            final subcategory = subcategories[index];
            return _SubcategoryCard(
              subcategory: subcategory,
              categoriesState: categoriesState,
              onEdit: () => _showEditDialog(context, ref, subcategory),
              onDelete: () => _showDeleteDialog(context, ref, subcategory),
            );
          },
        );
      },
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedFilePath;
    Uint8List? selectedFileBytes;
    String? selectedFileExtension;
    bool isUploading = false;
    Category? selectedCategory;

    // Get categories for dropdown
    final categoriesState = ref.read(categoriesControllerProvider);
    final categories = categoriesState.value ?? [];

    if (categories.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please add categories first before creating subcategories'),
          ),
        );
      }
      return;
    }

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Subcategory'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name Field
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Subcategory Name',
                    hintText: 'Enter subcategory name',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),

                // Description Field
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Enter description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // Parent Category Dropdown
                DropdownButtonFormField<Category>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Parent Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.title),
                    );
                  }).toList(),
                  onChanged: (category) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Icon Upload
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).colorScheme.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Icon (SVG/PNG/JPG)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (selectedFileBytes != null) ...[
                        Container(
                          width: 64,
                          height: 64,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Theme.of(context).colorScheme.outline),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: _buildIconPreview(selectedFileBytes!, selectedFileExtension!),
                        ),
                        const SizedBox(height: 8),
                      ],
                      ElevatedButton.icon(
                        onPressed: isUploading ? null : () async {
                          try {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['svg', 'png', 'jpg', 'jpeg'],
                              allowMultiple: false,
                            );

                            if (result != null && result.files.isNotEmpty) {
                              final file = result.files.first;
                              if (file.bytes != null) {
                                setState(() {
                                  selectedFilePath = file.name;
                                  selectedFileBytes = file.bytes;
                                  selectedFileExtension = file.extension?.toLowerCase();
                                });
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error selecting file: $e')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.upload_file),
                        label: Text(selectedFilePath ?? 'Select Icon File'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isUploading ||
                      nameController.text.trim().isEmpty ||
                      selectedCategory == null ||
                      selectedFileBytes == null
                  ? null
                  : () async {
                      setState(() {
                        isUploading = true;
                      });

                      try {
                        // Upload icon to Firebase Storage
                        final storageService = StorageService(FirebaseStorage.instance);
                        final fileName = '${DateTime.now().millisecondsSinceEpoch}_$selectedFilePath';
                        final iconUrl = await storageService.uploadBytes(
                          path: 'subcategories/$fileName',
                          data: selectedFileBytes!,
                          contentType: _getContentType(selectedFileExtension!),
                        );

                        // Create subcategory
                        final subcategory = Subcategory(
                          id: '',
                          categoryId: selectedCategory!.id,
                          title: nameController.text.trim(),
                          iconUrl: iconUrl,
                          categoryName: selectedCategory!.title,
                          superCategoryId: selectedCategory!.superCategoryId,
                          superCategoryName: selectedCategory!.superCategoryName,
                        );

                        // Save to Firestore
                        await ref.read(subcategoriesControllerProvider.notifier).addSubcategory(subcategory);

                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Subcategory added successfully')),
                          );
                        }
                      } catch (e) {
                        setState(() {
                          isUploading = false;
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error adding subcategory: $e')),
                          );
                        }
                      }
                    },
              child: isUploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref, Subcategory subcategory) async {
    final nameController = TextEditingController(text: subcategory.title);
    // final descriptionController = TextEditingController(text: subcategory.description ?? '');
    String? selectedFilePath;
    Uint8List? selectedFileBytes;
    String? selectedFileExtension;
    bool isUploading = false;
    bool iconChanged = false;
    Category? selectedCategory;

    // Get categories for dropdown
    final categoriesState = ref.read(categoriesControllerProvider);
    final categories = categoriesState.value ?? [];

    // Find current parent category
    selectedCategory = categories.firstWhere(
      (cat) => cat.id == subcategory.categoryId,
      orElse: () => categories.isNotEmpty ? categories.first : Category(
          superCategoryId: '',id: '', title: '',
          iconUrl: null,
          superCategoryName: ''
      ),
    );

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Subcategory'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name Field
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Subcategory Name',
                    hintText: 'Enter subcategory name',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),

                // Description Field
                // TextField(
                //   controller: descriptionController,
                //   decoration: const InputDecoration(
                //     labelText: 'Description (Optional)',
                //     hintText: 'Enter description',
                //     border: OutlineInputBorder(),
                //   ),
                //   maxLines: 3,
                // ),
                const SizedBox(height: 16),

                // Parent Category Dropdown
                DropdownButtonFormField<Category>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Parent Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.title),
                    );
                  }).toList(),
                  onChanged: (category) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Icon Upload
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).colorScheme.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Icon (SVG/PNG/JPG)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),

                      // Current icon preview
                      if (subcategory.iconUrl != null) ...[
                        Text(
                          'Current Icon:',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(color: Theme.of(context).colorScheme.outline),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: _buildNetworkIconPreview(subcategory.iconUrl!),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // New icon selection
                      if (selectedFileBytes != null) ...[
                        Text(
                          'New Icon:',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(color: Theme.of(context).colorScheme.outline),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: _buildIconPreview(selectedFileBytes!, selectedFileExtension!),
                        ),
                        const SizedBox(height: 8),
                      ],

                      ElevatedButton.icon(
                        onPressed: isUploading ? null : () async {
                          try {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['svg', 'png', 'jpg', 'jpeg'],
                              allowMultiple: false,
                            );

                            if (result != null && result.files.isNotEmpty) {
                              final file = result.files.first;
                              if (file.bytes != null) {
                                setState(() {
                                  selectedFilePath = file.name;
                                  selectedFileBytes = file.bytes;
                                  selectedFileExtension = file.extension?.toLowerCase();
                                  iconChanged = true;
                                });
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error selecting file: $e')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.upload_file),
                        label: Text(selectedFilePath ?? 'Replace Icon File'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isUploading || nameController.text.trim().isEmpty || selectedCategory == null
                  ? null
                  : () async {
                      setState(() {
                        isUploading = true;
                      });

                      try {
                        String? newIconUrl = subcategory.iconUrl;

                        // Upload new icon if changed
                        if (iconChanged && selectedFileBytes != null) {
                          final storageService = StorageService(FirebaseStorage.instance);
                          final fileName = '${DateTime.now().millisecondsSinceEpoch}_$selectedFilePath';
                          newIconUrl = await storageService.uploadBytes(
                            path: 'subcategories/$fileName',
                            data: selectedFileBytes!,
                            contentType: _getContentType(selectedFileExtension!),
                          );

                          // Delete old icon from storage
                          if (subcategory.iconUrl != null) {
                            try {
                              await FirebaseStorage.instance.refFromURL(subcategory.iconUrl!).delete();
                            } catch (e) {
                              // Ignore errors when deleting old file
                            }
                          }
                        }

                        // Update subcategory
                        final updatedSubcategory = subcategory.copyWith(
                          title: nameController.text.trim(),
                          categoryId: selectedCategory!.id,
                          iconUrl: newIconUrl,
                        );


                        // Save to Firestore
                        await ref.read(subcategoriesControllerProvider.notifier).updateSubcategory(updatedSubcategory);

                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Subcategory updated successfully')),
                          );
                        }
                      } catch (e) {
                        setState(() {
                          isUploading = false;
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error updating subcategory: $e')),
                          );
                        }
                      }
                    },
              child: isUploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref, Subcategory subcategory) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subcategory'),
        content: Text(
          'Are you sure you want to delete "${subcategory.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Delete icon from storage
        if (subcategory.iconUrl != null) {
          try {
            await FirebaseStorage.instance.refFromURL(subcategory.iconUrl!).delete();
          } catch (e) {
            // Ignore errors when deleting file
          }
        }

        // Delete from Firestore
        await ref.read(subcategoriesControllerProvider.notifier).deleteSubcategory(subcategory.id);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Subcategory deleted successfully')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting subcategory: $e')),
          );
        }
      }
    }
  }

  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'svg':
        return 'image/svg+xml';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  Widget _buildIconPreview(Uint8List bytes, String extension) {
    if (extension == 'svg') {
      return SvgPicture.memory(
        bytes,
        fit: BoxFit.contain,
      );
    } else {
      return Image.memory(
        bytes,
        fit: BoxFit.contain,
      );
    }
  }

  Widget _buildNetworkIconPreview(String url) {
    if (url.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(
        url,
        fit: BoxFit.contain,
        placeholderBuilder: (context) => const Icon(Icons.image),
      );
    } else {
      return Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.image),
      );
    }
  }
}

class _SubcategoryCard extends StatelessWidget {
  final Subcategory subcategory;
  final AsyncValue<List<Category>> categoriesState;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SubcategoryCard({
    required this.subcategory,
    required this.categoriesState,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon and Actions Row
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: subcategory.iconUrl != null
                          ? _buildIconPreview(subcategory.iconUrl!)
                          : Icon(
                              Icons.subdirectory_arrow_right,
                              color: Theme.of(context).colorScheme.primary,
                              size: 32,
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Name
                  Text(
                    subcategory.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Parent Category
                  categoriesState.when(
                    loading: () => const Text('Loading...', style: TextStyle(fontSize: 12)),
                    error: (_, __) => const Text('Error loading category', style: TextStyle(fontSize: 12)),
                    data: (categories) {
                      final parentCategory = categories.firstWhere(
                        (cat) => cat.id == subcategory.categoryId,
                        orElse: () => Category(superCategoryId: '',id: '', title: 'Unknown Category', iconUrl: null, superCategoryName: ''),
                      );
                      return Text(
                        'Parent: ${parentCategory.title}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),

                  // Description
                  // if (subcategory.description != null && subcategory.description!.isNotEmpty) ...[
                  //   const SizedBox(height: 4),
                  //   Text(
                  //     subcategory.description!,
                  //     style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  //       color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  //     ),
                  //     maxLines: 2,
                  //     overflow: TextOverflow.ellipsis,
                  //   ),
                  // ],

                ],
              ),
            ),
          ),

          // Actions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconPreview(String url) {
    if (url.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(
        url,
        fit: BoxFit.contain,
        placeholderBuilder: (context) => Icon(
          Icons.subdirectory_arrow_right,
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    } else {
      return Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.subdirectory_arrow_right,
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }
}
