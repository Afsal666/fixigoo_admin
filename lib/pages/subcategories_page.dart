// ui/subcategories_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';
import '../providers/controller_providers.dart';
import '../models/admin_models.dart';
import '../services/storage_service.dart';

class SubcategoriesPage extends ConsumerStatefulWidget {
  const SubcategoriesPage({super.key});

  @override
  ConsumerState<SubcategoriesPage> createState() => _SubcategoriesPageState();
}

class _SubcategoriesPageState extends ConsumerState<SubcategoriesPage> {
  bool _isRefreshing = false;

  Future<void> _refreshSubcategories() async {
    setState(() => _isRefreshing = true);
    try {
      await ref.read(subcategoriesControllerProvider.notifier).loadSubcategories(forceRefresh: true);
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subcategoriesState = ref.watch(subcategoriesControllerProvider);
    final categoriesState = ref.watch(categoriesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Subcategories'),
        actions: [
          IconButton(
            icon: _isRefreshing
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshSubcategories,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshSubcategories,
        child: subcategoriesState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: $error', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _refreshSubcategories,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (subcategories) => subcategories.isEmpty
              ? const Center(child: Text('No subcategories yet'))
              : _buildSubcategoriesGrid(subcategories, categoriesState),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSubcategoriesGrid(List<Subcategory> subcategories, AsyncValue<List<Category>> categoriesState) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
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
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    Uint8List? selectedFileBytes;
    String? selectedFileExtension;
    bool isUploading = false;
    Category? selectedCategory;

    final categories = ref.read(categoriesControllerProvider).value ?? [];
    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add categories first')),
      );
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
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Subcategory Name'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Category>(
                  value: selectedCategory ?? categories.first,
                  decoration: const InputDecoration(labelText: 'Parent Category'),
                  items: categories.map((category) => DropdownMenuItem(
                    value: category,
                    child: Text(category.title),
                  )).toList(),
                  onChanged: (category) => setState(() => selectedCategory = category),
                ),
                const SizedBox(height: 16),
                _buildIconUploadSection(context, selectedFileBytes, selectedFileExtension, (fileBytes, extension) {
                  setState(() {
                    selectedFileBytes = fileBytes;
                    selectedFileExtension = extension;
                  });
                }, isUploading),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: isUploading || nameController.text.isEmpty || selectedCategory == null || selectedFileBytes == null
                  ? null
                  : () async {
                setState(() => isUploading = true);
                try {
                  final storageService = StorageService(FirebaseStorage.instance);
                  final fileName = '${DateTime.now().millisecondsSinceEpoch}';
                  final iconUrl = await storageService.uploadBytes(
                    path: 'subcategories/$fileName',
                    data: selectedFileBytes!,
                    contentType: _getContentType(selectedFileExtension!),
                  );

                  final subcategory = Subcategory(
                    id: '',
                    categoryId: selectedCategory!.id,
                    title: nameController.text.trim(),
                    iconUrl: iconUrl,
                    categoryName: selectedCategory!.title,
                    superCategoryId: selectedCategory!.superCategoryId,
                    superCategoryName: selectedCategory!.superCategoryName,
                  );

                  await ref.read(subcategoriesControllerProvider.notifier).addSubcategory(subcategory);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  setState(() => isUploading = false);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
              child: isUploading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref, Subcategory subcategory) async {
    final nameController = TextEditingController(text: subcategory.title);
    Uint8List? selectedFileBytes;
    String? selectedFileExtension;
    bool isUploading = false;
    bool iconChanged = false;
    Category? selectedCategory;

    final categories = ref.read(categoriesControllerProvider).value ?? [];
    selectedCategory = categories.firstWhere(
          (cat) => cat.id == subcategory.categoryId,
      orElse: () => categories.first,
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
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Subcategory Name'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Category>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Parent Category'),
                  items: categories.map((category) => DropdownMenuItem(
                    value: category,
                    child: Text(category.title),
                  )).toList(),
                  onChanged: (category) => setState(() => selectedCategory = category),
                ),
                const SizedBox(height: 16),
                _buildIconEditSection(context, subcategory.iconUrl, selectedFileBytes, selectedFileExtension, (fileBytes, extension) {
                  setState(() {
                    selectedFileBytes = fileBytes;
                    selectedFileExtension = extension;
                    iconChanged = true;
                  });
                }, isUploading),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: isUploading || nameController.text.isEmpty || selectedCategory == null
                  ? null
                  : () async {
                setState(() => isUploading = true);
                try {
                  String? newIconUrl = subcategory.iconUrl;

                  if (iconChanged && selectedFileBytes != null) {
                    final storageService = StorageService(FirebaseStorage.instance);
                    final fileName = '${DateTime.now().millisecondsSinceEpoch}';
                    newIconUrl = await storageService.uploadBytes(
                      path: 'subcategories/$fileName',
                      data: selectedFileBytes!,
                      contentType: _getContentType(selectedFileExtension!),
                    );

                    if (subcategory.iconUrl.isNotEmpty) {
                      try {
                        await FirebaseStorage.instance.refFromURL(subcategory.iconUrl).delete();
                      } catch (e) {}
                    }
                  }

                  final updatedSubcategory = subcategory.copyWith(
                    title: nameController.text.trim(),
                    categoryId: selectedCategory!.id,
                    iconUrl: newIconUrl,
                  );

                  await ref.read(subcategoriesControllerProvider.notifier).updateSubcategory(updatedSubcategory);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  setState(() => isUploading = false);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
              child: isUploading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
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
        content: Text('Delete "${subcategory.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        if (subcategory.iconUrl.isNotEmpty) {
          try {
            await FirebaseStorage.instance.refFromURL(subcategory.iconUrl).delete();
          } catch (e) {}
        }
        await ref.read(subcategoriesControllerProvider.notifier).deleteSubcategory(subcategory.id);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Widget _buildIconUploadSection(BuildContext context, Uint8List? fileBytes, String? extension, Function(Uint8List, String) onFileSelected, bool isUploading) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Text('Icon (SVG/PNG/JPG)'),
          const SizedBox(height: 12),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey),
            ),
            child: fileBytes != null
                ? _buildIconPreview(fileBytes, extension!)
                : const Icon(Icons.upload, size: 32),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: isUploading ? null : () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['svg', 'png', 'jpg', 'jpeg'],
              );
              if (result != null && result.files.isNotEmpty) {
                final file = result.files.first;
                if (file.bytes != null) {
                  onFileSelected(file.bytes!, file.extension?.toLowerCase() ?? 'png');
                }
              }
            },
            icon: const Icon(Icons.upload_file),
            label: const Text('Select Icon'),
          ),
        ],
      ),
    );
  }

  Widget _buildIconEditSection(BuildContext context, String? currentIconUrl, Uint8List? newFileBytes, String? extension, Function(Uint8List, String) onFileSelected, bool isUploading) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Text('Icon (SVG/PNG/JPG)'),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  const Text('Current', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: currentIconUrl != null
                        ? _buildNetworkIconPreview(currentIconUrl)
                        : const Icon(Icons.image),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text('New', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: newFileBytes != null
                        ? _buildIconPreview(newFileBytes, extension!)
                        : const Icon(Icons.upload, size: 24),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: isUploading ? null : () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['svg', 'png', 'jpg', 'jpeg'],
              );
              if (result != null && result.files.isNotEmpty) {
                final file = result.files.first;
                if (file.bytes != null) {
                  onFileSelected(file.bytes!, file.extension?.toLowerCase() ?? 'png');
                }
              }
            },
            icon: const Icon(Icons.upload_file),
            label: const Text('Replace Icon'),
          ),
        ],
      ),
    );
  }

  Widget _buildIconPreview(Uint8List bytes, String extension) {
    if (extension == 'svg') {
      return SvgPicture.memory(bytes, fit: BoxFit.contain);
    } else {
      return Image.memory(bytes, fit: BoxFit.contain);
    }
  }

  Widget _buildNetworkIconPreview(String url) {
    if (url.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(url, fit: BoxFit.contain);
    } else {
      return Image.network(url, fit: BoxFit.contain);
    }
  }

  String _getContentType(String extension) {
    switch (extension) {
      case 'svg': return 'image/svg+xml';
      case 'png': return 'image/png';
      case 'jpg': case 'jpeg': return 'image/jpeg';
      default: return 'application/octet-stream';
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
      elevation: 2,color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      // color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: SvgPicture.network(
                        subcategory.iconUrl,
                        fit: BoxFit.contain,
                        placeholderBuilder: (context) => const Icon(Icons.category, size: 30),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    subcategory.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  _buildParentCategory(),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParentCategory() {
    return categoriesState.when(
      loading: () => const Text('Loading...', style: TextStyle(fontSize: 12, color: Colors.grey)),
      error: (_, __) => const Text('Unknown', style: TextStyle(fontSize: 12, color: Colors.grey)),
      data: (categories) {
        final parent = categories.firstWhere(
              (cat) => cat.id == subcategory.categoryId,
          orElse: () => Category(
            id: 'unknown', title: 'Unknown', iconUrl: null, superCategoryId: '', superCategoryName: '',
          ),
        );
        return Text(
          'Parent: ${parent.title}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}


