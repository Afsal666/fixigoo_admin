import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_models.dart';

class FirestoreService {
  FirestoreService(this._db);
  final FirebaseFirestore _db;

  // Collections
  CollectionReference<Map<String, dynamic>> get _categories => _db.collection('Categories');
  CollectionReference<Map<String, dynamic>> get _subcategories => _db.collection('Subcategories');
  CollectionReference<Map<String, dynamic>> get _providers => _db.collection('Providers');
  CollectionReference<Map<String, dynamic>> get _banners => _db.collection('Banners');
  CollectionReference<Map<String, dynamic>> get _bookings => _db.collection('Bookings');
  CollectionReference<Map<String, dynamic>> get _users => _db.collection('Users');
  CollectionReference<Map<String, dynamic>> get _reports => _db.collection('Reports');

  // 1. Categories CRUD
  Future<Category> createCategory(Category category) async {
    final doc = await _categories.add(category.toMap());
    return category.copyWith(id: doc.id);
  }

  Future<Category?> getCategory(String id) async {
    final doc = await _categories.doc(id).get();
    if (!doc.exists) return null;
    return Category.fromMap(doc.id, doc.data()!);
  }

  Future<List<Category>> listCategories() async {
    final snap = await _categories.get();
    return snap.docs.map((d) => Category.fromMap(d.id, d.data())).toList();
  }

  Future<void> updateCategory(Category category) async {
    await _categories.doc(category.id).update(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _categories.doc(id).delete();
  }

  // 2. Subcategories CRUD
  Future<Subcategory> createSubcategory(Subcategory subcategory) async {
    final doc = await _subcategories.add(subcategory.toMap());
    return subcategory.copyWith(id: doc.id);
  }

  Future<Subcategory?> getSubcategory(String id) async {
    final doc = await _subcategories.doc(id).get();
    if (!doc.exists) return null;
    return Subcategory.fromMap(doc.id, doc.data()!);
  }

  Future<List<Subcategory>> listSubcategories({String? categoryId}) async {
    Query<Map<String, dynamic>> query = _subcategories;
    if (categoryId != null) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }
    final snap = await query.get();
    return snap.docs.map((d) => Subcategory.fromMap(d.id, d.data())).toList();
  }

  Future<void> updateSubcategory(Subcategory subcategory) async {
    await _subcategories.doc(subcategory.id).update(subcategory.toMap());
  }

  Future<void> deleteSubcategory(String id) async {
    await _subcategories.doc(id).delete();
  }

  // 3. Providers CRUD
  Future<ServiceProvider> createProvider(ServiceProvider provider) async {
    final doc = await _providers.add(provider.toMap());
    return provider.copyWith(id: doc.id);
  }

  Future<ServiceProvider?> getProvider(String id) async {
    final doc = await _providers.doc(id).get();
    if (!doc.exists) return null;
    return ServiceProvider.fromMap(doc.id, doc.data()!);
  }

  Future<List<ServiceProvider>> listProviders({bool? verified}) async {
    Query<Map<String, dynamic>> query = _providers;
    if (verified != null) {
      query = query.where('verified', isEqualTo: verified);
    }
    final snap = await query.get();
    return snap.docs.map((d) => ServiceProvider.fromMap(d.id, d.data())).toList();
  }

  Future<void> updateProvider(ServiceProvider provider) async {
    await _providers.doc(provider.id).update(provider.toMap());
  }

  Future<void> deleteProvider(String id) async {
    await _providers.doc(id).delete();
  }

  // 4. Banners CRUD
  Future<BannerItem> createBanner(BannerItem banner) async {
    final doc = await _banners.add(banner.toMap());
    return banner.copyWith(id: doc.id);
  }

  Future<BannerItem?> getBanner(String id) async {
    final doc = await _banners.doc(id).get();
    if (!doc.exists) return null;
    return BannerItem.fromMap(doc.id, doc.data()!);
  }

  Future<List<BannerItem>> listBanners() async {
    final snap = await _banners.orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => BannerItem.fromMap(d.id, d.data())).toList();
  }

  Future<void> updateBanner(BannerItem banner) async {
    await _banners.doc(banner.id).update(banner.toMap());
  }

  Future<void> deleteBanner(String id) async {
    await _banners.doc(id).delete();
  }

  // 5. Bookings CRUD
  Future<Booking> createBooking(Booking booking) async {
    final doc = await _bookings.add(booking.toMap());
    return booking.copyWith(id: doc.id);
  }

  Future<Booking?> getBooking(String id) async {
    final doc = await _bookings.doc(id).get();
    if (!doc.exists) return null;
    return Booking.fromMap(doc.id, doc.data()!);
  }

  Future<List<Booking>> listBookings({String? userId, String? providerId, String? status}) async {
    Query<Map<String, dynamic>> query = _bookings;
    if (userId != null) query = query.where('userId', isEqualTo: userId);
    if (providerId != null) query = query.where('providerId', isEqualTo: providerId);
    if (status != null) query = query.where('status', isEqualTo: status);
    final snap = await query.orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList();
  }

  Future<void> updateBooking(Booking booking) async {
    await _bookings.doc(booking.id).update(booking.toMap());
  }

  Future<void> deleteBooking(String id) async {
    await _bookings.doc(id).delete();
  }

  // 6. Users CRUD
  Future<AppUser> createUser(AppUser user) async {
    final doc = await _users.add(user.toMap());
    return user.copyWith(id: doc.id);
  }

  Future<AppUser?> getUser(String id) async {
    final doc = await _users.doc(id).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  }

  Future<List<AppUser>> listUsers() async {
    final snap = await _users.orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList();
  }

  Future<void> updateUser(AppUser user) async {
    await _users.doc(user.id).update(user.toMap());
  }

  Future<void> deleteUser(String id) async {
    await _users.doc(id).delete();
  }
}


