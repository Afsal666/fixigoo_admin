import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/banners_repository.dart';

class BannersController extends StateNotifier<AsyncValue<List<BannerItem>>> {
  BannersController(this._repository) : super(const AsyncValue.loading()) {
    loadBanners();
  }

  final BannersRepository _repository;

  Future<void> loadBanners() async {
    state = const AsyncValue.loading();
    try {
      final banners = await _repository.getBanners();
      state = AsyncValue.data(banners);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addBanner(BannerItem banner) async {
    try {
      final newBanner = await _repository.addBanner(banner);
      state.whenData((banners) {
        state = AsyncValue.data([...banners, newBanner]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateBanner(BannerItem banner) async {
    try {
      await _repository.updateBanner(banner);
      state.whenData((banners) {
        final updatedBanners = banners.map((b) => b.id == banner.id ? banner : b).toList();
        state = AsyncValue.data(updatedBanners);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteBanner(String id) async {
    try {
      await _repository.deleteBanner(id);
      state.whenData((banners) {
        final filteredBanners = banners.where((b) => b.id != id).toList();
        state = AsyncValue.data(filteredBanners);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<BannerItem?> getBannerById(String id) async {
    try {
      return await _repository.getBannerById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
