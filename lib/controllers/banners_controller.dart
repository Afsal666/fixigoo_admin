import 'package:cloud_firestore/cloud_firestore.dart';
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



  /// Reorder in-memory and persist the new order to Firestore.
// inside BannersController
  Future<void> reorderBanners(int oldIndex, int newIndex) async {
    state.whenData((banners) async {
      final updated = [...banners];

      // Move item in the list
      final moved = updated.removeAt(oldIndex);
      updated.insert(newIndex, moved);

      // Create Firestore batch
      final batch = FirebaseFirestore.instance.batch();

      for (int i = 0; i < updated.length; i++) {
        final banner = updated[i];
        final docRef = FirebaseFirestore.instance.collection('Banners').doc(banner.id);

        // Update order field in batch
        batch.update(docRef, {"order": i});
      }

      try {
        await batch.commit(); // ✅ all updates in one request
        state = AsyncValue.data(updated);
      } catch (e, st) {
        state = AsyncValue.error(e, st);
      }
    });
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
