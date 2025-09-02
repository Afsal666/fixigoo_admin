import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/bookings_repository.dart';

class BookingsController extends StateNotifier<AsyncValue<List<Booking>>> {
  BookingsController(this._repository) : super(const AsyncValue.loading()) {
    loadBookings();
  }

  final BookingsRepository _repository;

  /// ✅ Create booking (preferred way)
  Future<void> createBooking({
    required String userId,
    required String providerId,
    required String serviceId,
    required String subcategoryId,
    required String date,
    required String time,
    required double amount,
  }) async {
    try {
      final newBooking = await _repository.createBooking(
        userId: userId,
        providerId: providerId,
        serviceId: serviceId,
        subcategoryId: subcategoryId,
        date: date,
        time: time,
        amount: amount,
      );

      // append to state without clearing old data
      state = state.whenData((bookings) => [...bookings, newBooking]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Get all bookings
  Future<void> loadBookings({
    String? userId,
    String? providerId,
    String? status,
    String? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    state = const AsyncValue.loading();
    try {
      final bookings = await _repository.getBookings(
        userId: userId,
        providerId: providerId,
        status: status,
        paymentStatus: paymentStatus,
        startDate: startDate,
        endDate: endDate,
      );
      state = AsyncValue.data(bookings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Update booking
  Future<void> updateBooking(Booking booking) async {
    try {
      await _repository.updateBooking(booking);
      state = state.whenData((bookings) {
        final updated = bookings.map((b) => b.id == booking.id ? booking : b).toList();
        return updated;
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Delete booking
  Future<void> deleteBooking(String id) async {
    try {
      await _repository.deleteBooking(id);
      state = state.whenData((bookings) => bookings.where((b) => b.id != id).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Get booking by ID
  Future<Booking?> getBookingById(String id) async {
    try {
      return await _repository.getBookingById(id);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}