// ui/categories_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';
import '../providers/controller_providers.dart';
import '../models/admin_models.dart';
import '../services/storage_service.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  bool _isRefreshing = false;

  Future<void> _refreshCategories() async {
    setState(() => _isRefreshing = true);
    try {
      await ref.read(categoriesControllerProvider.notifier).loadCategories(forceRefresh: true);
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesState = ref.watch(categoriesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
        actions: [
          IconButton(
            icon: _isRefreshing
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshCategories,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshCategories,
        child: categoriesState.when(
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
                  onPressed: _refreshCategories,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (categories) => categories.isEmpty
              ? const Center(child: Text('No categories yet'))
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryCard(
                category: category,
                onEdit: () => _showEditDialog(context, ref, category),
                onDelete: () => _showDeleteDialog(context, ref, category),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    Uint8List? selectedSvgBytes;
    bool isUploading = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Category Name'),
              ),
              const SizedBox(height: 16),
              _buildIconUploadSection(context, selectedSvgBytes, (fileBytes) {
                setState(() => selectedSvgBytes = fileBytes);
              }, isUploading),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: isUploading || nameController.text.isEmpty || selectedSvgBytes == null
                  ? null
                  : () async {
                setState(() => isUploading = true);
                try {
                  final storageService = StorageService(FirebaseStorage.instance);
                  final fileName = '${DateTime.now().millisecondsSinceEpoch}';
                  final iconUrl = await storageService.uploadBytes(
                    path: 'categories/$fileName',
                    data: selectedSvgBytes!,
                    contentType: 'image/svg+xml',
                  );

                  final category = Category(
                    superCategoryId: '',
                    id: '',
                    title: nameController.text.trim(),
                    iconUrl: iconUrl,
                    superCategoryName: '',
                  );

                  await ref.read(categoriesControllerProvider.notifier).addCategory(category);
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

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref, Category category) async {
    final nameController = TextEditingController(text: category.title);
    Uint8List? selectedSvgBytes;
    bool isUploading = false;
    bool iconChanged = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Category Name'),
              ),
              const SizedBox(height: 16),
              _buildIconEditSection(context, category.iconUrl, selectedSvgBytes, (fileBytes) {
                setState(() {
                  selectedSvgBytes = fileBytes;
                  iconChanged = true;
                });
              }, isUploading),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: isUploading || nameController.text.isEmpty
                  ? null
                  : () async {
                setState(() => isUploading = true);
                try {
                  String? newIconUrl = category.iconUrl;

                  if (iconChanged && selectedSvgBytes != null) {
                    final storageService = StorageService(FirebaseStorage.instance);
                    final fileName = '${DateTime.now().millisecondsSinceEpoch}';
                    newIconUrl = await storageService.uploadBytes(
                      path: 'categories/$fileName',
                      data: selectedSvgBytes!,
                      contentType: 'image/svg+xml',
                    );

                    if (category.iconUrl != null) {
                      try {
                        await FirebaseStorage.instance.refFromURL(category.iconUrl!).delete();
                      } catch (e) {}
                    }
                  }

                  final updatedCategory = category.copyWith(
                    title: nameController.text.trim(),
                    iconUrl: newIconUrl,
                  );

                  await ref.read(categoriesControllerProvider.notifier).updateCategory(updatedCategory);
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

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref, Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "${category.title}"?'),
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
        if (category.iconUrl != null) {
          try {
            await FirebaseStorage.instance.refFromURL(category.iconUrl!).delete();
          } catch (e) {}
        }
        await ref.read(categoriesControllerProvider.notifier).deleteCategory(category.id);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Widget _buildIconUploadSection(BuildContext context, Uint8List? fileBytes, Function(Uint8List) onFileSelected, bool isUploading) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Text('SVG Icon'),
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
                ? SvgPicture.memory(fileBytes, fit: BoxFit.contain)
                : const Icon(Icons.upload, size: 32),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: isUploading ? null : () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['svg'],
              );
              if (result != null && result.files.isNotEmpty) {
                final file = result.files.first;
                if (file.bytes != null) onFileSelected(file.bytes!);
              }
            },
            icon: const Icon(Icons.upload_file),
            label: const Text('Select Icon'),
          ),
        ],
      ),
    );
  }

  Widget _buildIconEditSection(BuildContext context, String? currentIconUrl, Uint8List? newFileBytes, Function(Uint8List) onFileSelected, bool isUploading) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Text('SVG Icon'),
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
                        ? SvgPicture.network(currentIconUrl, fit: BoxFit.contain)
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
                        ? SvgPicture.memory(newFileBytes, fit: BoxFit.contain)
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
                allowedExtensions: ['svg'],
              );
              if (result != null && result.files.isNotEmpty) {
                final file = result.files.first;
                if (file.bytes != null) onFileSelected(file.bytes!);
              }
            },
            icon: const Icon(Icons.upload_file),
            label: const Text('Replace Icon'),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: category.iconUrl != null
              ? SvgPicture.network(
            category.iconUrl!,
            fit: BoxFit.contain,
          )
              : const Icon(Icons.category),
        ),
        title: Text(
          category.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit, color: Colors.blue),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}