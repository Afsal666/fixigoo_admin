import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/providers_repository.dart';

class ProvidersController extends StateNotifier<AsyncValue<List<ServiceProvider>>> {
  ProvidersController(this._repository) : super(const AsyncValue.loading()) {
    loadProviders();
  }

  final ProvidersRepository _repository;

  Future<void> loadProviders({bool? verified}) async {
    state = const AsyncValue.loading();
    try {
      final providers = await _repository.getProviders(verified: verified);
      state = AsyncValue.data(providers);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addProvider(ServiceProvider provider) async {
    try {
      final newProvider = await _repository.addProvider(provider);
      state.whenData((providers) {
        state = AsyncValue.data([...providers, newProvider]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateProvider(ServiceProvider provider) async {
    try {
      await _repository.updateProvider(provider);
      state.whenData((providers) {
        final updatedProviders = providers.map((p) => p.id == provider.id ? provider : p).toList();
        state = AsyncValue.data(updatedProviders);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteProvider(String id) async {
    try {
      await _repository.deleteProvider(id);
      state.whenData((providers) {
        final filteredProviders = providers.where((p) => p.id != id).toList();
        state = AsyncValue.data(filteredProviders);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<ServiceProvider?> getProviderById(String id) async {
    try {
      return await _repository.getProviderById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
