// repositories/bookings_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class BookingsRepository {
  BookingsRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  static const String _cacheKey = 'bookings_cache';
  static const Duration _cacheDuration = Duration(hours: 1);

  Future<List<Booking>> getBookings({
    String? userId,
    String? providerId,
    String? status,
    String? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await _getCachedBookings(
          userId, providerId, status, paymentStatus, startDate, endDate
      );
      if (cached != null) return cached;
    }

    final freshData = await _firestoreService.listBookings(
      userId: userId,
      providerId: providerId,
      status: status,
      paymentStatus: paymentStatus,
      startDate: startDate,
      endDate: endDate,
    );

    await _cacheBookings(freshData, userId, providerId, status, paymentStatus, startDate, endDate);
    return freshData;
  }

  Future<List<Booking>?> _getCachedBookings(
      String? userId,
      String? providerId,
      String? status,
      String? paymentStatus,
      DateTime? startDate,
      DateTime? endDate,
      ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _buildCacheKey(userId, providerId, status, paymentStatus, startDate, endDate);
      final cachedData = prefs.getString(cacheKey);

      if (cachedData != null) {
        final cache = json.decode(cachedData);
        final timestamp = DateTime.parse(cache['timestamp']);

        if (DateTime.now().difference(timestamp) < _cacheDuration) {
          final data = cache['bookings'] as List;
          return data.map((b) => Booking.fromMap(b['id'], b['data'])).toList();
        } else {
          await prefs.remove(cacheKey);
        }
      }
    } catch (e) {
      await _clearCache();
    }
    return null;
  }

  Future<void> _cacheBookings(
      List<Booking> bookings,
      String? userId,
      String? providerId,
      String? status,
      String? paymentStatus,
      DateTime? startDate,
      DateTime? endDate,
      ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _buildCacheKey(userId, providerId, status, paymentStatus, startDate, endDate);
      final cacheData = {
        'timestamp': DateTime.now().toIso8601String(),
        'bookings': bookings.map((b) => {
          'id': b.id,
          'data': _convertBookingToSerializable(b.toMap()),
        }).toList(),
      };
      await prefs.setString(cacheKey, json.encode(cacheData));
    } catch (e) {
      print('Error caching bookings: $e');
    }
  }

  Map<String, dynamic> _convertBookingToSerializable(Map<String, dynamic> bookingMap) {
    final serializableMap = Map<String, dynamic>.from(bookingMap);

    // Convert Timestamp to milliseconds since epoch
    if (serializableMap['createdAt'] != null) {
      if (serializableMap['createdAt'] is DateTime) {
        serializableMap['createdAt'] = (serializableMap['createdAt'] as DateTime).millisecondsSinceEpoch;
      }
    }

    if (serializableMap['updatedAt'] != null) {
      if (serializableMap['updatedAt'] is DateTime) {
        serializableMap['updatedAt'] = (serializableMap['updatedAt'] as DateTime).millisecondsSinceEpoch;
      }
    }

    return serializableMap;
  }

  String _buildCacheKey(
      String? userId,
      String? providerId,
      String? status,
      String? paymentStatus,
      DateTime? startDate,
      DateTime? endDate,
      ) {
    final params = [
      if (userId != null) 'user_$userId',
      if (providerId != null) 'provider_$providerId',
      if (status != null) 'status_$status',
      if (paymentStatus != null) 'payment_$paymentStatus',
      if (startDate != null) 'start_${startDate.millisecondsSinceEpoch}',
      if (endDate != null) 'end_${endDate.millisecondsSinceEpoch}',
    ];
    return params.isEmpty ? _cacheKey : '${_cacheKey}_${params.join('_')}';
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) => key.startsWith(_cacheKey)).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  Future<Booking> createBooking({
    required String userId,
    required String providerId,
    required String serviceId,
    required String subcategoryId,
    required String date,
    required String time,
    required double amount,
  }) async {
    final result = await _firestoreService.createBooking(
      userId: userId,
      providerId: providerId,
      serviceId: serviceId,
      subcategoryId: subcategoryId,
      date: date,
      time: time,
      amount: amount,
    );
    await _clearCache();
    return result;
  }

  Future<void> updateBooking(Booking booking) async {
    await _firestoreService.updateBooking(booking);
    await _clearCache();
  }

  Future<void> deleteBooking(String id) async {
    await _firestoreService.deleteBooking(id);
    await _clearCache();
  }

  Future<Booking?> getBookingById(String id) async {
    return await _firestoreService.getBooking(id);
  }
}