import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class ProvidersRepository {
  ProvidersRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  Future<List<ServiceProvider>> getProviders({bool? verified}) async {
    return await _firestoreService.listProviders(verified: verified);
  }

  Future<ServiceProvider?> getProviderById(String id) async {
    return await _firestoreService.getProvider(id);
  }

  Future<ServiceProvider> addProvider(ServiceProvider provider) async {
    return await _firestoreService.createProvider(provider);
  }

  Future<void> updateProvider(ServiceProvider provider) async {
    await _firestoreService.updateProvider(provider);
  }

  Future<void> deleteProvider(String id) async {
    await _firestoreService.deleteProvider(id);
  }
}
