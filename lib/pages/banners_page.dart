// ui/banners_page.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/admin_models.dart';
import '../providers/controller_providers.dart';
import '../services/storage_service.dart';

class BannersPage extends ConsumerStatefulWidget {
  const BannersPage({super.key});
  @override
  ConsumerState<BannersPage> createState() => _BannersPageState();
}

class _BannersPageState extends ConsumerState<BannersPage> {
  bool _isRefreshing = false;

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(bannersControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Banners Management"),
        actions: [
          IconButton(
            icon: _isRefreshing
                ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshBanners,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshBanners,
        child: bannersAsync.when(
          data: (banners) {
            if (banners.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text("No banners yet", style: TextStyle(fontSize: 16)),
                  ],
                ),
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: banners.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 16 / 9,
              ),
              itemBuilder: (context, index) {
                final banner = banners[index];
                return BannerCard(
                  key: ValueKey(banner.id),
                  banner: banner,
                  onEdit: () => showDialog(
                    context: context,
                    builder: (_) => BannerFormDialog(banner: banner),
                  ),
                  onDelete: () => _deleteDialog(banner),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text("Error: $e", textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _refreshBanners,
                  child: const Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const BannerFormDialog(),
        ),
      ),
    );
  }

  Future<void> _refreshBanners() async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      await ref.read(bannersControllerProvider.notifier).loadBanners(forceRefresh: true);
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  void _deleteDialog(BannerItem banner) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Banner?"),
        content: const Text("Are you sure you want to delete this banner?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(bannersControllerProvider.notifier).deleteBanner(banner.id);
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}

class BannerCard extends StatelessWidget {
  final BannerItem banner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const BannerCard({
    super.key,
    required this.banner,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              banner.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image, size: 40, color: Colors.red),
                );
              },
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Row(
              children: [
                IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    onPressed: onEdit
                ),
                IconButton(
                    icon: const Icon(Icons.delete, color: Colors.white),
                    onPressed: onDelete
                ),
              ],
            ),
          ),
          if (banner.linkToService != null)
            Positioned(
              bottom: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                color: Colors.black54,
                child: Text(
                  banner.linkToService!,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BannerFormDialog extends ConsumerStatefulWidget {
  final BannerItem? banner;
  const BannerFormDialog({super.key, this.banner});

  @override
  ConsumerState<BannerFormDialog> createState() => _BannerFormDialogState();
}

class _BannerFormDialogState extends ConsumerState<BannerFormDialog> {
  Uint8List? _pickedImage;
  late String? _selectedService;
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.banner?.linkToService;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.banner == null ? "Add Banner" : "Edit Banner"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 280,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: _buildImagePreview(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _selectedService,
                decoration: const InputDecoration(
                  labelText: "Link to Service (optional)",
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) => _selectedService = val.isEmpty ? null : val,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: _isSubmitting ? null : () => Navigator.pop(context),
            child: const Text("Cancel")
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2)
          )
              : const Text("Save"),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    if (_pickedImage != null) {
      return Image.memory(_pickedImage!, fit: BoxFit.cover);
    }

    if (widget.banner != null && widget.banner!.imageUrl.isNotEmpty) {
      return Image.network(
        widget.banner!.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 48),
      );
    }

    return const Center(child: Icon(Icons.image, size: 48));
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _pickedImage = result.files.single.bytes!;
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;

    setState(() => _isSubmitting = true);

    try {
      String imageUrl = widget.banner?.imageUrl ?? '';

      if (_pickedImage != null) {
        final path = "banners/${DateTime.now().millisecondsSinceEpoch}.jpg";
        imageUrl = await StorageService(FirebaseStorage.instance).uploadBytes(
          path: path,
          data: _pickedImage!,
          contentType: "image/jpeg",
        );
      }

      final banner = BannerItem(
        id: widget.banner?.id ?? '',
        imageUrl: imageUrl,
        linkToService: _selectedService,
        createdAt: widget.banner?.createdAt ?? DateTime.now(),

      );

      final controller = ref.read(bannersControllerProvider.notifier);

      if (widget.banner == null) {
        await controller.addBanner(banner);
      } else {
        await controller.updateBanner(banner);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}