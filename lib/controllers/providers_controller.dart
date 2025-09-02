import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/providers_repository.dart';

class ProvidersController extends StateNotifier<AsyncValue<List<ServiceProvider>>> {
  ProvidersController(this._repository) : super(const AsyncValue.loading()) {
    loadProvidersWithFilter();
  }

  final ProvidersRepository _repository;
  String? _currentStatus; // "pending", "verified", "blocked", or null (all)
  String? _currentSearch;
  DocumentSnapshot? _lastDoc;
  bool _hasMore = true;
  List<ServiceProvider> _allProviders = [];

  // Future<void> loadProviders({bool reset = true}) async {
  //   if (reset) {
  //     _lastDoc = null;
  //     _hasMore = true;
  //     _allProviders = [];
  //     state = const AsyncValue.loading();
  //   }
  //
  //   if (!_hasMore) return;
  //
  //   try {
  //     final query = firestore._providers.orderBy('createdAt', descending: true).limit(10);
  //
  //     Query<Map<String, dynamic>> finalQuery = query;
  //     if (_currentStatus != null) {
  //       finalQuery = finalQuery.where('status', isEqualTo: _currentStatus);
  //     }
  //     if (_lastDoc != null) {
  //       finalQuery = finalQuery.startAfterDocument(_lastDoc!);
  //     }
  //
  //     final snapshot = await finalQuery.get();
  //
  //     if (snapshot.docs.isNotEmpty) {
  //       _lastDoc = snapshot.docs.last;
  //       _allProviders.addAll(
  //         snapshot.docs.map((doc) => ServiceProvider.fromMap(doc.id, doc.data())),
  //       );
  //     } else {
  //       _hasMore = false;
  //     }
  //
  //     state = AsyncValue.data(List.from(_allProviders));
  //   } catch (e, st) {
  //     state = AsyncValue.error(e, st);
  //   }
  // }


  Future<void> setFilter(String? status) async {
    _currentStatus = status;
    await loadProvidersWithFilter();
  }

  Future<void> loadProvidersWithFilter() async {
    state = const AsyncValue.loading();
    try {
      final providers = await _repository.getProviders(status: _currentStatus);
      state = AsyncValue.data(providers);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
  //
  // // 🔎 Search (name or phone, with status filter if active)
  // Future<void> searchProviders({String? query}) async {
  //   state = const AsyncValue.loading();
  //   try {
  //     _currentSearch = query;
  //     final providers = await _repository.searchProviders(
  //       name: query,
  //       phone: query,
  //       status: _currentStatus,
  //     );
  //     state = AsyncValue.data(providers);
  //   } catch (error, stackTrace) {
  //     state = AsyncValue.error(error, stackTrace);
  //   }
  // }

  Future<void> addProvider(ServiceProvider provider) async {
    try {
      final newProvider = await _repository.addProvider(provider);

      // 🔹 Only show if it matches current filter
      if (_currentStatus == null || _currentStatus == providerStatusToString(newProvider.status)) {
        state.whenData((providers) {
          state = AsyncValue.data([...providers, newProvider]);
        });
      }

    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateProvider(ServiceProvider provider) async {
    try {
      await _repository.updateProvider(provider);

      state.whenData((providers) {
        // 🔹 Remove if no longer matches filter
        final updatedList = providers
            .map((p) => p.id == provider.id ? provider : p)
            .where((p) => _currentStatus == null || _currentStatus == providerStatusToString(p.status))
            .toList();
        state = AsyncValue.data(updatedList);
      });

    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteProvider(String id) async {
    try {
      await _repository.deleteProvider(id);
      state.whenData((providers) {
        final filtered = providers.where((p) => p.id != id).toList();
        state = AsyncValue.data(filtered);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }


  /// Get provider details by ID
  Future<ServiceProvider?> getProviderById(String id) async {
    try {
      return await _repository.getProviderById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
