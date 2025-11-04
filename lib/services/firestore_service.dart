import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_models.dart';

class FirestoreService {
  FirestoreService(this._db);
  final FirebaseFirestore _db;

  // Collection
  CollectionReference <Map<String,dynamic>> get _superCategories => _db.collection('SuperCategories');
  CollectionReference <Map<String,dynamic>> get _services => _db.collection('services');
  CollectionReference<Map<String, dynamic>> get _categories => _db.collection('Categories');
  CollectionReference<Map<String, dynamic>> get _subcategories => _db.collection('Subcategories');
  CollectionReference<Map<String, dynamic>> get _providers => _db.collection('Providers');
  CollectionReference<Map<String, dynamic>> get _banners => _db.collection('Banners');
  CollectionReference<Map<String, dynamic>> get _bookings => _db.collection('Bookings');
  CollectionReference<Map<String, dynamic>> get _users => _db.collection('Users');
  CollectionReference<Map<String, dynamic>> get _reports => _db.collection('Reports');


  // Services






  // Super Categories
  Future<SuperCategory> createSuperCategory(SuperCategory superCategory)async{
    final doc =  await _superCategories.add(superCategory.toMap());
    return superCategory.copyWith(id:  doc.id);
  }

Future <SuperCategory?> getSuperCategory (String id)async{
    final doc = await _superCategories.doc(id).get();
    if(!doc.exists){
      return null;
    }
    return SuperCategory.fromMap(doc.id, doc.data()!);
}

Future<List<SuperCategory>> listSuperCategory()async{
    final snap = await _superCategories.get();
    return snap.docs.map((e) => SuperCategory.fromMap(e.id,e.data()),).toList();
}

Future<void> updateSuperCategory (SuperCategory superCategory)async{
 await _superCategories.doc(superCategory.id).update(superCategory.toMap());
}

  Future<void> deleteSuperCategory (String id)async{
    await _superCategories.doc(id).delete();
  }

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

  Future<List<Category>> listCategories({String? superCategoryId}) async {
    Query<Map<String, dynamic>> query = _categories;
    if (superCategoryId != null) {
      query = query.where('superCategoryId', isEqualTo: superCategoryId);
    }
    final snap = await query.get();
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

  Future<ServiceProvider> createPartner(ServiceProvider provider) async {
    final doc = await _providers.add(provider.toMap());
    return provider.copyWith(id: doc.id);
  }

  Future<ServiceProvider?> getPartner(String id) async {
    final doc = await _providers.doc(id).get();
    if (!doc.exists) return null;
    return ServiceProvider.fromMap(doc.id, doc.data()!);
  }

  // // 🔎 Search Providers (prefix search on name/phone + optional status filter)
  // Future<List<ServiceProvider>> searchProviders({
  //   String? name,
  //   String? phone,
  //   String? status,
  // }) async {
  //   final hasName = name != null && name.trim().isNotEmpty;
  //   final hasPhone = phone != null && phone.trim().isNotEmpty;
  //
  //   // If no query provided, just return by status (or all)
  //   if (!hasName && !hasPhone) {
  //     return listProviders(status: status);
  //   }
  //
  //   // Helper to run a single-field prefix query: orderBy(field).startAt...endAt
  //   Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _queryByField(
  //       String field,
  //       String value,
  //       ) async {
  //     Query<Map<String, dynamic>> q = _providers;
  //     if (status != null) {
  //       q = q.where('status', isEqualTo: status);
  //     }
  //     q = q.orderBy(field).startAt([value]).endAt(['$value\uf8ff']);
  //     final snap = await q.get();
  //     return snap.docs;
  //   }
  //
  //   // Run up to two queries (name + phone) and merge results by doc id
  //   final Map<String, Map<String, dynamic>> merged = {};
  //
  //   if (hasName) {
  //     final docs = await _queryByField('name', name!.trim());
  //     for (final d in docs) merged[d.id] = d.data();
  //   }
  //
  //   if (hasPhone) {
  //     final docs = await _queryByField('phone', phone!.trim());
  //     for (final d in docs) merged[d.id] = d.data();
  //   }
  //
  //   return merged.entries
  //       .map((e) => ServiceProvider.fromMap(e.key, e.value))
  //       .toList();
  // }


  Future<List<ServiceProvider>> listPartnersPaginated({
    String? status,
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    Query<Map<String, dynamic>> query = _providers.orderBy('createdAt', descending: true).limit(limit);

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();

    return snapshot.docs
        .map((doc) => ServiceProvider.fromMap(doc.id, doc.data()))
        .toList();
  }


  Future<List<ServiceProvider>> searchPartner(String query) async {
    final snap = await _providers
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: "$query\uf8ff")
        .get();

    final phoneSnap = await _providers
        .where('phone', isGreaterThanOrEqualTo: query)
        .where('phone', isLessThanOrEqualTo: "$query\uf8ff")
        .get();

    final allDocs = [...snap.docs, ...phoneSnap.docs];
    final unique = {for (var d in allDocs) d.id: d}.values.toList();

    return unique
        .map((d) => ServiceProvider.fromMap(d.id, d.data()))
        .toList();
  }


  Future<List<ServiceProvider>> listPartner({String? status}) async {
    Query query = _providers;

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => ServiceProvider.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }


  Future<List<ServiceProvider>> listPartnersByStatus({required String status}) async {
    final snapshot =  await _providers
        .where('status', isEqualTo: status)
        .get();

    return snapshot.docs
        .map((doc) => ServiceProvider.fromMap(doc.id, doc.data()))
        .toList();
  }



  Future<void> updatePartner(ServiceProvider provider) async {
    await _providers.doc(provider.id).update(provider.toMap());
  }

  Future<void> deletePartner(String id) async {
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
    final snap = await _banners.get();
    return snap.docs.map((d) => BannerItem.fromMap(d.id, d.data())).toList();
  }

  Future<void> updateBanner(BannerItem banner) async {
    await _banners.doc(banner.id).update(banner.toMap());
  }

  Future<void> deleteBanner(String id) async {
    await _banners.doc(id).delete();
  }

  // 5. Bookings CRUD
  // Future<Booking> createBooking(Booking booking) async {
  //   final doc = await _bookings.add(booking.toMap());
  //   return booking.copyWith(id: doc.id);
  // }


  Future<Booking> createBooking({
    required String userId,
    required String providerId,
    required String serviceId,
    required String subcategoryId,
    required String date,
    required String time,
    required double amount,
  }) async {
    final now = DateTime.now();

    // 🔹 Fetch related docs once
    final userDoc = await _users.doc(userId).get();
    final providerDoc = await _providers.doc(providerId).get();
    final serviceDoc = await _categories.doc(serviceId).get();
    final subDoc = await _subcategories.doc(subcategoryId).get();

    final booking = Booking(
      id: "",
      userId: userId,
      userName: userDoc.data()?['name'] ?? "Unknown",
      providerId: providerId,
      providerName: providerDoc.data()?['name'] ?? "Unknown",
      serviceId: serviceId,
      serviceName: serviceDoc.data()?['title'] ?? "Unknown",
      subcategoryId: subcategoryId,
      subcategoryName: subDoc.data()?['title'] ?? "Unknown",
      date: date,
      time: time,
      status: BookingStatus.pending,
      paymentStatus: PaymentStatus.unpaid,
      amount: amount,
      createdAt: now,
      updatedAt: now,
    );

    final doc = await _bookings.add(booking.toMap());

    return booking.copyWith(id: doc.id);
  }


  Future<Booking?> getBooking(String id) async {
    final doc = await _bookings.doc(id).get();
    if (!doc.exists) return null;
    return Booking.fromMap(doc.id, doc.data()!);
  }

  // Future<List<Booking>> listBookings({String? userId, String? providerId, String? status}) async {
  //   Query<Map<String, dynamic>> query = _bookings;
  //   if (userId != null) query = query.where('userId', isEqualTo: userId);
  //   if (providerId != null) query = query.where('providerId', isEqualTo: providerId);
  //   if (status != null) query = query.where('status', isEqualTo: status);
  //   final snap = await query.orderBy('createdAt', descending: true).get();
  //   return snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList();
  // }
  //




  Future<List<Booking>> listBookings({
    String? userId,
    String? providerId,
    String? status,
    String? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Query<Map<String, dynamic>> query = _bookings;

    if (userId != null)       query = query.where('userId', isEqualTo: userId);
    if (providerId != null)   query = query.where('providerId', isEqualTo: providerId);
    if (status != null)       query = query.where('status', isEqualTo: status);
    if (paymentStatus != null)query = query.where('paymentStatus', isEqualTo: paymentStatus);
    if (startDate != null)    query = query.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    if (endDate != null)      query = query.where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate));

    // Firestore requires ordering by the same field used in range filters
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


