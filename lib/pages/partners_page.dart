import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/providers_controller.dart';
import '../models/admin_models.dart';
import '../providers/controller_providers.dart';


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/providers_controller.dart';
import '../models/admin_models.dart';


class ProvidersPage extends ConsumerStatefulWidget {
  const ProvidersPage({super.key});

  @override
  ConsumerState<ProvidersPage> createState() => _ProvidersPageState();
}

class _ProvidersPageState extends ConsumerState<ProvidersPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String?> _tabs = [null, "pending", "verified", "blocked"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      final controller = ref.read(providersControllerProvider.notifier);
      controller.setFilter(_tabs[_tabController.index]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final providersState = ref.watch(providersControllerProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCupertinoDialog(context: context, builder: (context) => AddProviderDialog(),),
        icon: const Icon(Icons.add),
        label: const Text('Add Provider'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),


      appBar: AppBar(
        title: const Text("Providers Management"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Pending"),
            Tab(text: "Verified"),
            Tab(text: "Blocked"),
          ],
        ),
      ),
      body: providersState.when(
        data: (providers) {
          if (providers.isEmpty) {
            return const Center(child: Text("No providers found"));
          }
          return ListView.builder(
            itemCount: providers.length,
            itemBuilder: (context, index) {
              final provider = providers[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(provider.name),
                  subtitle: Text(
                    "${provider.phone} • ${provider.location}\nStatus: ${providerStatusToString(provider.status)}",
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      final controller = ref.read(providersControllerProvider.notifier);
                      if (value == "verify") {
                        await controller.updateProvider(
                          provider.copyWith(status: ProviderStatus.verified),
                        );
                      } else if (value == "block") {
                        await controller.updateProvider(
                          provider.copyWith(status: ProviderStatus.blocked),
                        );
                      } else if (value == "pending") {
                        await controller.updateProvider(
                          provider.copyWith(status: ProviderStatus.pending),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: "verify", child: Text("Mark as Verified")),
                      const PopupMenuItem(value: "block", child: Text("Block")),
                      const PopupMenuItem(value: "pending", child: Text("Set Pending")),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text("Error: $e")),
      ),
    );
  }
}


class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: false,
      onSelected: (_) => onSelected(),
    );
  }
}

/// 🔹 Provider Details Dialog

class ProviderDetailsDialog extends StatelessWidget {
  final ServiceProvider provider;

  const ProviderDetailsDialog({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    provider.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Chip(
                    label: Text(
                      provider.status.name.toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: provider.status == ProviderStatus.verified
                        ? Colors.green
                        : provider.status == ProviderStatus.blocked
                        ? Colors.red
                        : Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Text("Phone: ${provider.phone}"),
              Text("Location: ${provider.location}"),
              Text("Type: ${provider.type.name}"),
              const SizedBox(height: 16),

              // 🔹 Services section
              const Text(
                "Services Offered",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              provider.subcategoryIds.isEmpty
                  ? const Text("No services assigned.")
                  : FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance
                    .collection('subcategories')
                    .where(FieldPath.documentId,
                    whereIn: provider.subcategoryIds)
                    .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Text("No services found in database.");
                  }

                  final subcats = snapshot.data!.docs
                      .map((doc) => Subcategory.fromMap(
                    doc.id,
                    doc.data() as Map<String, dynamic>,
                  ))
                      .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: subcats
                        .map((s) => ListTile(
                      leading: s.iconUrl != null
                          ? Image.network(s.iconUrl,
                          width: 30, height: 30)
                          : const Icon(Icons.build),
                      title: Text(s.title),
                      subtitle: Text(
                          s.title ?? "No description"),
                    ))
                        .toList(),
                  );
                },
              ),

              const SizedBox(height: 20),

              // 🔹 Close button
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class AddProviderDialog extends ConsumerStatefulWidget {
  const AddProviderDialog({super.key});

  @override
  ConsumerState<AddProviderDialog> createState() => _AddProviderDialogState();
}

class _AddProviderDialogState extends ConsumerState<AddProviderDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  ProviderType _selectedType = ProviderType.individual;
  List<String> _selectedSubcategoryIds = [];

  @override
  Widget build(BuildContext context) {
    final providersController = ref.read(providersControllerProvider.notifier);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Add Provider",
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                // Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Provider Name"),
                  validator: (v) =>
                  v == null || v.isEmpty ? "Name required" : null,
                ),
                const SizedBox(height: 12),

                // Phone
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: "Phone Number"),
                  validator: (v) =>
                  v == null || v.isEmpty ? "Phone required" : null,
                ),
                const SizedBox(height: 12),

                // Location
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(labelText: "Location"),
                  validator: (v) =>
                  v == null || v.isEmpty ? "Location required" : null,
                ),
                const SizedBox(height: 12),

                // Provider Type Dropdown
                DropdownButtonFormField<ProviderType>(
                  value: _selectedType,
                  decoration:
                  const InputDecoration(labelText: "Provider Type"),
                  items: ProviderType.values
                      .map((t) => DropdownMenuItem(
                    value: t,
                    child: Text(t.name.toUpperCase()),
                  ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedType = v);
                  },
                ),
                const SizedBox(height: 12),

                // Subcategory Multi-Select
                Consumer(builder: (context, ref, _) {
                  final subcategoriesAsync =
                  ref.watch(subcategoriesControllerProvider); // Riverpod provider

                  return subcategoriesAsync.when(
                    data: (subcategories) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Select Services",
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            children: subcategories.map((s) {
                              final isSelected =
                              _selectedSubcategoryIds.contains(s.id);
                              return FilterChip(
                                label: Text(s.title),
                                selected: isSelected,
                                onSelected: (val) {
                                  setState(() {
                                    if (val) {
                                      _selectedSubcategoryIds.add(s.id);
                                    } else {
                                      _selectedSubcategoryIds.remove(s.id);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (err, _) => Text("Error: $err"),
                  );
                }),
                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel")),
                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final provider = ServiceProvider(
                            id: '', // Firestore will assign
                            type: _selectedType,
                            name: _nameController.text.trim(),
                            phone: _phoneController.text.trim(),
                            location: _locationController.text.trim(),
                            status: ProviderStatus.pending,
                            createdAt: DateTime.now(),
                            subcategoryIds: _selectedSubcategoryIds,
                          );
                          await providersController.addProvider(provider);
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      child: const Text("Add"),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

