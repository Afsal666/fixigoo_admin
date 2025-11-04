// controllers/bookings_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/bookings_repository.dart';

class BookingsController extends StateNotifier<AsyncValue<List<Booking>>> {
  BookingsController(this._repository) : super(const AsyncValue.loading()) {
    loadBookings();
  }

  final BookingsRepository _repository;
  String? _currentStatus;
  String? _currentPaymentStatus;
  DateTime? _currentStartDate;
  DateTime? _currentEndDate;

  Future<void> loadBookings({
    String? userId,
    String? providerId,
    String? status,
    String? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
    bool forceRefresh = false,
  }) async {
    // Update current filters
    _currentStatus = status;
    _currentPaymentStatus = paymentStatus;
    _currentStartDate = startDate;
    _currentEndDate = endDate;

    state = const AsyncValue.loading();
    try {
      final bookings = await _repository.getBookings(
        userId: userId,
        providerId: providerId,
        status: status,
        paymentStatus: paymentStatus,
        startDate: startDate,
        endDate: endDate,
        forceRefresh: forceRefresh,
      );
      state = AsyncValue.data(bookings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refreshBookings() async {
    await loadBookings(
      status: _currentStatus,
      paymentStatus: _currentPaymentStatus,
      startDate: _currentStartDate,
      endDate: _currentEndDate,
      forceRefresh: true,
    );
  }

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

      state = state.whenData((bookings) => [...bookings, newBooking]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateBooking(Booking booking) async {
    try {
      await _repository.updateBooking(booking);
      state = state.whenData((bookings) {
        final updated = bookings.map((b) => b.id == booking.id ? booking : b).toList();
        return updated;
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteBooking(String id) async {
    try {
      await _repository.deleteBooking(id);
      state = state.whenData((bookings) => bookings.where((b) => b.id != id).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<Booking?> getBookingById(String id) async {
    try {
      return await _repository.getBookingById(id);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}