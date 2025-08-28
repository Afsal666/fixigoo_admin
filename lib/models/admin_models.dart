import 'package:cloud_firestore/cloud_firestore.dart';

T? _asNullable<T>(dynamic value) => value is T ? value : null;

DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

String? _asString(dynamic value) => value?.toString();

// 1. Categories
class Category {
  Category({required this.id, required this.name, this.svgIconUrl});
  final String id;
  final String name;
  final String? svgIconUrl;

  Category copyWith({String? id, String? name, String? svgIconUrl}) =>
      Category(id: id ?? this.id, name: name ?? this.name, svgIconUrl: svgIconUrl ?? this.svgIconUrl);

  Map<String, dynamic> toMap() => {
        'name': name,
        'svgIconUrl': svgIconUrl,
      };

  static Category fromMap(String id, Map<String, dynamic> map) => Category(
        id: id,
        name: _asString(map['name']) ?? '',
        svgIconUrl: _asString(map['svgIconUrl']),
      );
}

// 2. Subcategories
class Subcategory {
  Subcategory({required this.id, required this.categoryId, required this.name, this.iconUrl, this.description});
  final String id;
  final String categoryId;
  final String name;
  final String? iconUrl;
  final String? description;

  Subcategory copyWith({String? id, String? categoryId, String? name, String? iconUrl, String? description}) =>
      Subcategory(
        id: id ?? this.id,
        categoryId: categoryId ?? this.categoryId,
        name: name ?? this.name,
        iconUrl: iconUrl ?? this.iconUrl,
        description: description ?? this.description,
      );

  Map<String, dynamic> toMap() => {
        'categoryId': categoryId,
        'name': name,
        'iconUrl': iconUrl,
        'description': description,
      };

  static Subcategory fromMap(String id, Map<String, dynamic> map) => Subcategory(
        id: id,
        categoryId: _asString(map['categoryId']) ?? '',
        name: _asString(map['name']) ?? '',
        iconUrl: _asString(map['iconUrl']),
        description: _asString(map['description']),
      );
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
      return 'Individual';
    case ProviderType.team:
      return 'Team';
    case ProviderType.business:
      return 'Business';
  }
}

class ServiceProvider {
  ServiceProvider({required this.id, required this.type, required this.name, required this.phone, required this.location, required this.verified, required this.createdAt});
  final String id;
  final ProviderType type;
  final String name;
  final String phone;
  final String location;
  final bool verified;
  final DateTime createdAt;

  ServiceProvider copyWith({String? id, ProviderType? type, String? name, String? phone, String? location, bool? verified, DateTime? createdAt}) =>
      ServiceProvider(
        id: id ?? this.id,
        type: type ?? this.type,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        location: location ?? this.location,
        verified: verified ?? this.verified,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toMap() => {
        'type': _providerTypeToString(type),
        'name': name,
        'phone': phone,
        'location': location,
        'verified': verified,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  static ServiceProvider fromMap(String id, Map<String, dynamic> map) => ServiceProvider(
        id: id,
        type: _providerTypeFromString(_asString(map['type'])),
        name: _asString(map['name']) ?? '',
        phone: _asString(map['phone']) ?? '',
        location: _asString(map['location']) ?? '',
        verified: _asNullable<bool>(map['verified']) ?? false,
        createdAt: _toDateTime(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
}

// 4. Banners
class BannerItem {
  BannerItem({required this.id, required this.imageUrl, this.linkToService, required this.createdAt});
  final String id;
  final String imageUrl;
  final String? linkToService;
  final DateTime createdAt;

  BannerItem copyWith({String? id, String? imageUrl, String? linkToService, DateTime? createdAt}) => BannerItem(
        id: id ?? this.id,
        imageUrl: imageUrl ?? this.imageUrl,
        linkToService: linkToService ?? this.linkToService,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toMap() => {
        'imageUrl': imageUrl,
        'linkToService': linkToService,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  static BannerItem fromMap(String id, Map<String, dynamic> map) => BannerItem(
        id: id,
        imageUrl: _asString(map['imageUrl']) ?? '',
        linkToService: _asString(map['linkToService']),
        createdAt: _toDateTime(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
}

// 5. Bookings
enum BookingStatus { pending, accepted, completed, cancelled }
enum PaymentStatus { paid, unpaid, refunded }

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

class Booking {
  Booking({required this.id, required this.userId, required this.providerId, required this.serviceId, required this.subcategoryId, required this.date, required this.time, required this.status, required this.paymentStatus, required this.amount, required this.createdAt, required this.updatedAt});
  final String id;
  final String userId;
  final String providerId;
  final String serviceId;
  final String subcategoryId;
  final String date; // stored as string (e.g., ISO or display)
  final String time; // stored as string
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final double amount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Booking copyWith({String? id, String? userId, String? providerId, String? serviceId, String? subcategoryId, String? date, String? time, BookingStatus? status, PaymentStatus? paymentStatus, double? amount, DateTime? createdAt, DateTime? updatedAt}) =>
      Booking(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        providerId: providerId ?? this.providerId,
        serviceId: serviceId ?? this.serviceId,
        subcategoryId: subcategoryId ?? this.subcategoryId,
        date: date ?? this.date,
        time: time ?? this.time,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        amount: amount ?? this.amount,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'providerId': providerId,
        'serviceId': serviceId,
        'subcategoryId': subcategoryId,
        'date': date,
        'time': time,
        'status': _bookingStatusToString(status),
        'paymentStatus': _paymentStatusToString(paymentStatus),
        'amount': amount,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  static Booking fromMap(String id, Map<String, dynamic> map) => Booking(
        id: id,
        userId: _asString(map['userId']) ?? '',
        providerId: _asString(map['providerId']) ?? '',
        serviceId: _asString(map['serviceId']) ?? '',
        subcategoryId: _asString(map['subcategoryId']) ?? '',
        date: _asString(map['date']) ?? '',
        time: _asString(map['time']) ?? '',
        status: _bookingStatusFromString(_asString(map['status'])),
        paymentStatus: _paymentStatusFromString(_asString(map['paymentStatus'])),
        amount: (map['amount'] is num) ? (map['amount'] as num).toDouble() : 0.0,
        createdAt: _toDateTime(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        updatedAt: _toDateTime(map['updatedAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
}

// 6. Users
class AppUser {
  AppUser({required this.id, required this.name, required this.email, required this.phone, required this.createdAt, required this.status});
  final String id;
  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;
  final String status; // e.g. Active/Blocked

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



