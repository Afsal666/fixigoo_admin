// models/admin_models.dart
import 'package:cloud_firestore/cloud_firestore.dart';

// Helper functions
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

DateTime? _toDateTimeFromAny(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (e) {
      return null;
    }
  }
  return null;
}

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
      iconUrl: map['iconUrl'] ?? '',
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
      iconUrl: iconUrl ?? this.iconUrl,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      superCategoryId: superCategoryId ?? this.superCategoryId,
      superCategoryName: superCategoryName ?? this.superCategoryName,
    );
  }
}



class Service1 {
  final String? id;
  final String name;
  final String serviceType;
  final String? svgIconUrl;
  final bool isActive;
  final List<String>? includedServices;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  Service1({
    this.id,
    required this.name,
    required this.serviceType,
    this.svgIconUrl,
    this.isActive = true,
    this.includedServices,
    this.createdAt,
    this.updatedAt,
  });

  // Convert Service to Map for Firestore
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'serviceType': serviceType,
      'svgIconUrl': svgIconUrl,
      'isActive': isActive,
      'includedServices': includedServices,
    };

    if (id == null) {
      map['createdAt'] = FieldValue.serverTimestamp();
    } else if (createdAt != null) {
      map['createdAt'] = createdAt;
    }

    map['updatedAt'] = FieldValue.serverTimestamp();
    return map;
  }

  // Create Service from Firestore Document
  factory Service1.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Service1(
      id: doc.id,
      name: data['name'] ?? '',
      serviceType: data['serviceType'] ?? 'wage',
      svgIconUrl: data['svgIconUrl'],
      isActive: data['isActive'] ?? true,
      includedServices: data['includedServices'] != null
          ? List<String>.from(data['includedServices'])
          : null,
      createdAt: data['createdAt'],
      updatedAt: data['updatedAt'],
    );
  }

  // Create Service from JSON for cache
  factory Service1.fromJson(Map<String, dynamic> json) {
    return Service1(
      id: json['id'],
      name: json['name'] ?? '',
      serviceType: json['serviceType'] ?? 'wage',
      svgIconUrl: json['svgIconUrl'],
      isActive: json['isActive'] ?? true,
      includedServices: json['includedServices'] != null
          ? List<String>.from(json['includedServices'])
          : null,
      createdAt: json['createdAt'] != null
          ? Timestamp.fromMillisecondsSinceEpoch(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? Timestamp.fromMillisecondsSinceEpoch(json['updatedAt'])
          : null,
    );
  }

  // Convert Service to JSON for cache
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'serviceType': serviceType,
      'svgIconUrl': svgIconUrl,
      'isActive': isActive,
      'includedServices': includedServices,
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  // Copy with method
  Service1 copyWith({
    String? id,
    String? name,
    String? serviceType,
    String? icon,
    String? svgIconUrl,
    bool? isActive,
    List<String>? includedServices,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return Service1(
      id: id ?? this.id,
      name: name ?? this.name,
      serviceType: serviceType ?? this.serviceType,
      svgIconUrl: svgIconUrl ?? this.svgIconUrl,
      isActive: isActive ?? this.isActive,
      includedServices: includedServices ?? this.includedServices,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Service(id: $id, name: $name, serviceType: $serviceType)';
  }
}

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
      return 'individual';
    case ProviderType.team:
      return 'team';
    case ProviderType.business:
      return 'business';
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
    'createdAt': createdAt.millisecondsSinceEpoch, // FIXED: Use milliseconds instead of Timestamp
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
        createdAt: _toDateTimeFromAny(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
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
  });

  final String id;
  final String imageUrl;
  final String? linkToService;
  final DateTime createdAt;

  BannerItem copyWith({
    String? id,
    String? imageUrl,
    String? linkToService,
    DateTime? createdAt,
  }) =>
      BannerItem(
        id: id ?? this.id,
        imageUrl: imageUrl ?? this.imageUrl,
        linkToService: linkToService ?? this.linkToService,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toMap() => {
    'imageUrl': imageUrl,
    'linkToService': linkToService,
    'createdAt': createdAt.millisecondsSinceEpoch, // FIXED: Use milliseconds instead of Timestamp
  };

  static BannerItem fromMap(String id, Map<String, dynamic> map) => BannerItem(
    id: id,
    imageUrl: map['imageUrl'] as String? ?? '',
    linkToService: map['linkToService'] as String?,
    createdAt: _toDateTimeFromAny(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
  );
}

// 5. Bookings
enum BookingStatus { pending, accepted, completed, cancelled }
enum PaymentStatus { paid, unpaid, refunded, failed }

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
      return 'pending';
    case BookingStatus.accepted:
      return 'accepted';
    case BookingStatus.completed:
      return 'completed';
    case BookingStatus.cancelled:
      return 'cancelled';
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
    case 'failed':
      return PaymentStatus.failed;
    default:
      return PaymentStatus.unpaid;
  }
}

String _paymentStatusToString(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.paid:
      return 'paid';
    case PaymentStatus.unpaid:
      return 'unpaid';
    case PaymentStatus.refunded:
      return 'refunded';
    case PaymentStatus.failed:
      return 'failed';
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
      'createdAt': createdAt.millisecondsSinceEpoch, // FIXED: Use milliseconds instead of Timestamp
      'updatedAt': updatedAt.millisecondsSinceEpoch, // FIXED: Use milliseconds instead of Timestamp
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
      createdAt: _toDateTimeFromAny(map['createdAt']) ?? DateTime.now(),
      updatedAt: _toDateTimeFromAny(map['updatedAt']) ?? DateTime.now(),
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

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.createdAt,
    required this.status,
  });

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    DateTime? createdAt,
    String? status,
  }) =>
      AppUser(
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
    'createdAt': createdAt.millisecondsSinceEpoch, // FIXED: Use milliseconds instead of Timestamp
    'status': status,
  };

  static AppUser fromMap(String id, Map<String, dynamic> map) => AppUser(
    id: id,
    name: _asString(map['name']) ?? '',
    email: _asString(map['email']) ?? '',
    phone: _asString(map['phone']) ?? '',
    createdAt: _toDateTimeFromAny(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    status: _asString(map['status']) ?? 'Active',
  );
}