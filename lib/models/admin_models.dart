import 'package:cloud_firestore/cloud_firestore.dart';

List<T>? _asList<T>(dynamic value) {
  if (value is List) {
    return value.whereType<T>().toList();
  }
  return null;
}

T? _asNullable<T>(dynamic value) => value is T ? value : null;

DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

String? _asString(dynamic value) => value?.toString();

// Super Category

class SuperCategory {
  final String id;
  final String name;
  final String? iconUrl; // optional

  SuperCategory({
    required this.id,
    required this.name,
    this.iconUrl,
  });

  SuperCategory copyWith({
    String? id,
    String? name,
    String? iconUrl,
  }) {
    return SuperCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      if (iconUrl != null) 'iconUrl': iconUrl,
    };
  }

  factory SuperCategory.fromMap(String id, Map<String, dynamic> map) {
    return SuperCategory(
      id: id,
      name: map['name'] ?? '',
      iconUrl: map['iconUrl'],
    );
  }
}


// 1. Categories
class Category {
  final String id;
  final String title;
  final String? iconUrl; // SVG icon stored in Firebase Storage
  final String superCategoryId;
  final String superCategoryName; // denormalized

  Category({
    required this.id,
    required this.title,
    this.iconUrl,
    required this.superCategoryId,
    required this.superCategoryName,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'iconUrl': iconUrl,
      'superCategoryId': superCategoryId,
      'superCategoryName': superCategoryName,
    };
  }

  factory Category.fromMap(String id, Map<String, dynamic> map) {
    return Category(
      id: id,
      title: map['title'] ?? '',
      iconUrl: map['iconUrl'],
      superCategoryId: map['superCategoryId'] ?? '',
      superCategoryName: map['superCategoryName'] ?? '',
    );
  }

  Category copyWith({
    String? id,
    String? title,
    String? iconUrl,
    String? superCategoryId,
    String? superCategoryName,
  }) {
    return Category(
      id: id ?? this.id,
      title: title ?? this.title,
      iconUrl: iconUrl ?? this.iconUrl,
      superCategoryId: superCategoryId ?? this.superCategoryId,
      superCategoryName: superCategoryName ?? this.superCategoryName,
    );
  }
}


// 2. Subcategories

class Subcategory {
  final String id;
  final String title;
  final String iconUrl; // optional
  final String categoryId;
  final String categoryName; // denormalized
  final String superCategoryId;
  final String superCategoryName; // denormalized

  Subcategory({
    required this.id,
    required this.title,
     required this.iconUrl,
    required this.categoryId,
    required this.categoryName,
    required this.superCategoryId,
    required this.superCategoryName,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'categoryId': categoryId,
      'iconUrl': iconUrl,
      'categoryName': categoryName,
      'superCategoryId': superCategoryId,
      'superCategoryName': superCategoryName,
    };
  }

  factory Subcategory.fromMap(String id, Map<String, dynamic> map) {
    return Subcategory(
      id: id,
      title: map['title'] ?? '',
      categoryId: map['categoryId'] ?? '',
      iconUrl: map['iconUrl'],

      categoryName: map['categoryName'] ?? '',
      superCategoryId: map['superCategoryId'] ?? '',
      superCategoryName: map['superCategoryName'] ?? '',
    );
  }

  Subcategory copyWith({
    String? id,
    String? title,
    String? iconUrl,
    String? categoryId,
    String? categoryName,
    String? superCategoryId,
    String? superCategoryName,
  }) {
    return Subcategory(
      id: id ?? this.id,
      title: title ?? this.title,
      iconUrl:  iconUrl ?? this.iconUrl,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      superCategoryId: superCategoryId ?? this.superCategoryId,
      superCategoryName: superCategoryName ?? this.superCategoryName,
    );
  }
}


// 2. Subcategories
// class Subcategory {
//   Subcategory({required this.id, required this.categoryId, required this.name, this.iconUrl, this.description});
//   final String id;
//   final String categoryId;
//   final String name;
//   final String? iconUrl;
//   final String? description;
//
//   Subcategory copyWith({String? id, String? categoryId, String? name, String? iconUrl, String? description}) =>
//       Subcategory(
//         id: id ?? this.id,
//         categoryId: categoryId ?? this.categoryId,
//         name: name ?? this.name,
//         iconUrl: iconUrl ?? this.iconUrl,
//         description: description ?? this.description,
//       );
//
//   Map<String, dynamic> toMap() => {
//         'categoryId': categoryId,
//         'name': name,
//         'iconUrl': iconUrl,
//         'description': description,
//       };
//
//   static Subcategory fromMap(String id, Map<String, dynamic> map) => Subcategory(
//         id: id,
//         categoryId: _asString(map['categoryId']) ?? '',
//         name: _asString(map['name']) ?? '',
//         iconUrl: _asString(map['iconUrl']),
//         description: _asString(map['description']),
//       );
// }

// 3. Providers

enum ProviderType { individual, team, business }

ProviderType _providerTypeFromString(String? value) {
  switch (value?.toLowerCase()) {
    case 'individual':
      return ProviderType.individual;
    case 'team':
      return ProviderType.team;
    case 'business':
      return ProviderType.business;
    default:
      return ProviderType.individual;
  }
}

String _providerTypeToString(ProviderType type) {
  switch (type) {
    case ProviderType.individual:
      return 'Individual';
    case ProviderType.team:
      return 'Team';
    case ProviderType.business:
      return 'Business';
  }
}

enum ProviderStatus { pending, verified, blocked }

ProviderStatus providerStatusFromString(String? value) {
  switch (value?.toLowerCase()) {
    case 'verified':
      return ProviderStatus.verified;
    case 'blocked':
      return ProviderStatus.blocked;
    case 'pending':
    default:
      return ProviderStatus.pending;
  }
}

String providerStatusToString(ProviderStatus status) {
  switch (status) {
    case ProviderStatus.pending:
      return 'pending';
    case ProviderStatus.verified:
      return 'verified';
    case ProviderStatus.blocked:
      return 'blocked';
  }
}

class ServiceProvider {
  ServiceProvider({
    required this.id,
    required this.type,
    required this.name,
    required this.phone,
    required this.location,
    required this.status,
    required this.createdAt,
    required this.subcategoryIds,
  });

  final String id;
  final ProviderType type;
  final String name;
  final String phone;
  final String location;
  final ProviderStatus status;
  final DateTime createdAt;
  final List<String> subcategoryIds;

  ServiceProvider copyWith({
    String? id,
    ProviderType? type,
    String? name,
    String? phone,
    String? location,
    ProviderStatus? status,
    DateTime? createdAt,
    List<String>? subcategoryIds,
  }) =>
      ServiceProvider(
        id: id ?? this.id,
        type: type ?? this.type,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        location: location ?? this.location,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        subcategoryIds: subcategoryIds ?? this.subcategoryIds,
      );

  Map<String, dynamic> toMap() => {
    'type': _providerTypeToString(type),
    'name': name,
    'phone': phone,
    'location': location,
    'status': providerStatusToString(status),
    'createdAt': Timestamp.fromDate(createdAt),
    'subcategoryIds': subcategoryIds,
  };

  static ServiceProvider fromMap(String id, Map<String, dynamic> map) =>
      ServiceProvider(
        id: id,
        type: _providerTypeFromString(_asString(map['type'])),
        name: _asString(map['name']) ?? '',
        phone: _asString(map['phone']) ?? '',
        location: _asString(map['location']) ?? '',
        status: providerStatusFromString(_asString(map['status'])),
        createdAt: _toDateTime(map['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        subcategoryIds: _asList<String>(map['subcategoryIds']) ?? [],
      );
}




// 4. Banners

class BannerItem {
  BannerItem({
    required this.id,
    required this.imageUrl,
    this.linkToService,
    required this.createdAt,
    this.order = 0,
  });

  final String id;
  final String imageUrl;
  final String? linkToService;
  final DateTime createdAt;
  final int order;

  BannerItem copyWith({
    String? id,
    String? imageUrl,
    String? linkToService,
    DateTime? createdAt,
    int? order,
  }) =>
      BannerItem(
        id: id ?? this.id,
        imageUrl: imageUrl ?? this.imageUrl,
        linkToService: linkToService ?? this.linkToService,
        createdAt: createdAt ?? this.createdAt,
        order: order ?? this.order,
      );

  Map<String, dynamic> toMap() => {
    'imageUrl': imageUrl,
    'linkToService': linkToService,
    'createdAt': Timestamp.fromDate(createdAt),
    'order': order,
  };

  static BannerItem fromMap(String id, Map<String, dynamic> map) => BannerItem(
    id: id,
    imageUrl: map['imageUrl'] as String? ?? '',
    linkToService: map['linkToService'] as String?,
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
    order: (map['order'] is int) ? (map['order'] as int) : (map['order'] is num ? (map['order'] as num).toInt() : 0),
  );
}


// 5. Bookings

enum BookingStatus { pending, accepted, completed, cancelled }
enum PaymentStatus { paid, unpaid, refunded }

// -----------------------------
// Helpers
// -----------------------------
BookingStatus _bookingStatusFromString(String? value) {
  switch (value?.toLowerCase()) {
    case 'pending':
      return BookingStatus.pending;
    case 'accepted':
      return BookingStatus.accepted;
    case 'completed':
      return BookingStatus.completed;
    case 'cancelled':
      return BookingStatus.cancelled;
    default:
      return BookingStatus.pending;
  }
}

String _bookingStatusToString(BookingStatus status) {
  switch (status) {
    case BookingStatus.pending:
      return 'Pending';
    case BookingStatus.accepted:
      return 'Accepted';
    case BookingStatus.completed:
      return 'Completed';
    case BookingStatus.cancelled:
      return 'Cancelled';
  }
}

PaymentStatus _paymentStatusFromString(String? value) {
  switch (value?.toLowerCase()) {
    case 'paid':
      return PaymentStatus.paid;
    case 'unpaid':
      return PaymentStatus.unpaid;
    case 'refunded':
      return PaymentStatus.refunded;
    default:
      return PaymentStatus.unpaid;
  }
}

String _paymentStatusToString(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.paid:
      return 'Paid';
    case PaymentStatus.unpaid:
      return 'Unpaid';
    case PaymentStatus.refunded:
      return 'Refunded';
  }
}

// -----------------------------
// Booking Model (Hybrid)
// -----------------------------
class Booking {
  final String id;

  // Relations
  final String userId;
  final String providerId;
  final String serviceId;
  final String subcategoryId;

  // Snapshots (for history + fast display)
  final String userName;
  final String providerName;
  final String serviceName;
  final String subcategoryName;

  // Core booking info
  final String date;
  final String time;
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final double amount;

  // Metadata
  final DateTime createdAt;
  final DateTime updatedAt;

  Booking({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.serviceId,
    required this.subcategoryId,
    required this.userName,
    required this.providerName,
    required this.serviceName,
    required this.subcategoryName,
    required this.date,
    required this.time,
    required this.status,
    required this.paymentStatus,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
  });

  // -----------------------------
  // CopyWith
  // -----------------------------
  Booking copyWith({
    String? id,
    String? userId,
    String? providerId,
    String? serviceId,
    String? subcategoryId,
    String? userName,
    String? providerName,
    String? serviceName,
    String? subcategoryName,
    String? date,
    String? time,
    BookingStatus? status,
    PaymentStatus? paymentStatus,
    double? amount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      providerId: providerId ?? this.providerId,
      serviceId: serviceId ?? this.serviceId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      userName: userName ?? this.userName,
      providerName: providerName ?? this.providerName,
      serviceName: serviceName ?? this.serviceName,
      subcategoryName: subcategoryName ?? this.subcategoryName,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // -----------------------------
  // To Map (Firestore)
  // -----------------------------
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'providerId': providerId,
      'serviceId': serviceId,
      'subcategoryId': subcategoryId,
      'userName': userName,
      'providerName': providerName,
      'serviceName': serviceName,
      'subcategoryName': subcategoryName,
      'date': date,
      'time': time,
      'status': _bookingStatusToString(status),
      'paymentStatus': _paymentStatusToString(paymentStatus),
      'amount': amount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // -----------------------------
  // From Map (Firestore)
  // -----------------------------
  static Booking fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      userId: (map['userId'] ?? '') as String,
      providerId: (map['providerId'] ?? '') as String,
      serviceId: (map['serviceId'] ?? '') as String,
      subcategoryId: (map['subcategoryId'] ?? '') as String,
      userName: (map['userName'] ?? 'Unknown') as String,
      providerName: (map['providerName'] ?? 'Unknown') as String,
      serviceName: (map['serviceName'] ?? 'Unknown') as String,
      subcategoryName: (map['subcategoryName'] ?? 'Unknown') as String,
      date: (map['date'] ?? '') as String,
      time: (map['time'] ?? '') as String,
      status: _bookingStatusFromString(map['status'] as String?),
      paymentStatus: _paymentStatusFromString(map['paymentStatus'] as String?),
      amount: (map['amount'] is num) ? (map['amount'] as num).toDouble() : 0.0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}





// 6. Users
class AppUser {

  final String id;
  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;
  final String status; // e.g. Active/Blocked
  AppUser({required this.id, required this.name, required this.email, required this.phone, required this.createdAt, required this.status});


  AppUser copyWith({String? id, String? name, String? email, String? phone, DateTime? createdAt, String? status}) => AppUser(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        createdAt: createdAt ?? this.createdAt,
        status: status ?? this.status,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'createdAt': Timestamp.fromDate(createdAt),
        'status': status,
      };

  static AppUser fromMap(String id, Map<String, dynamic> map) => AppUser(
        id: id,
        name: _asString(map['name']) ?? '',
        email: _asString(map['email']) ?? '',
        phone: _asString(map['phone']) ?? '',
        createdAt: _toDateTime(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        status: _asString(map['status']) ?? 'Active',
      );
}



