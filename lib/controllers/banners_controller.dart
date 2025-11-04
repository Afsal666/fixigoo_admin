// controllers/banners_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/banners_repository.dart';
import '../models/admin_models.dart';

class BannersController extends StateNotifier<AsyncValue<List<BannerItem>>> {
  final BannersRepository _repository;

  BannersController(this._repository) : super(const AsyncValue.loading()) {
    loadBanners();
  }

  Future<void> loadBanners({bool forceRefresh = false}) async {
    state = const AsyncValue.loading();
    try {
      final banners = await _repository.getBanners(forceRefresh: forceRefresh);
      state = AsyncValue.data(banners);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> addBanner(BannerItem banner) async {
    try {
      await _repository.addBanner(banner);
      await loadBanners(forceRefresh: true);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> updateBanner(BannerItem banner) async {
    try {
      await _repository.updateBanner(banner);
      await loadBanners(forceRefresh: true);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteBanner(String id) async {
    try {
      await _repository.deleteBanner(id);
      await loadBanners(forceRefresh: true);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}