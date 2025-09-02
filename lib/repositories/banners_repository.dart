import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class BannersRepository {
  BannersRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  Future<List<BannerItem>> getBanners() async {
    return await _firestoreService.listBanners();
  }

  Future<BannerItem?> getBannerById(String id) async {
    return await _firestoreService.getBanner(id);
  }

  Future<BannerItem> addBanner(BannerItem banner) async {
    return await _firestoreService.createBanner(banner);
  }

  Future<void> updateBanner(BannerItem banner) async {
    await _firestoreService.updateBanner(banner);
  }



  Future<void> deleteBanner(String id) async {
    await _firestoreService.deleteBanner(id);
  }
}
