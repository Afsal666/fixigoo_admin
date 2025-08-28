import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/bookings_repository.dart';

class BookingsController extends StateNotifier<AsyncValue<List<Booking>>> {
  BookingsController(this._repository) : super(const AsyncValue.loading()) {
    loadBookings();
  }

  final BookingsRepository _repository;

  Future<void> loadBookings({String? userId, String? providerId, String? status}) async {
    state = const AsyncValue.loading();
    try {
      final bookings = await _repository.getBookings(userId: userId, providerId: providerId, status: status);
      state = AsyncValue.data(bookings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addBooking(Booking booking) async {
    try {
      final newBooking = await _repository.addBooking(booking);
      state.whenData((bookings) {
        state = AsyncValue.data([...bookings, newBooking]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateBooking(Booking booking) async {
    try {
      await _repository.updateBooking(booking);
      state.whenData((bookings) {
        final updatedBookings = bookings.map((b) => b.id == booking.id ? booking : b).toList();
        state = AsyncValue.data(updatedBookings);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteBooking(String id) async {
    try {
      await _repository.deleteBooking(id);
      state.whenData((bookings) {
        final filteredBookings = bookings.where((b) => b.id != id).toList();
        state = AsyncValue.data(filteredBookings);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Booking?> getBookingById(String id) async {
    try {
      return await _repository.getBookingById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
