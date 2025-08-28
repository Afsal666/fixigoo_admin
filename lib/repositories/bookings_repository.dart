import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class BookingsRepository {
  BookingsRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  Future<List<Booking>> getBookings({String? userId, String? providerId, String? status}) async {
    return await _firestoreService.listBookings(userId: userId, providerId: providerId, status: status);
  }

  Future<Booking?> getBookingById(String id) async {
    return await _firestoreService.getBooking(id);
  }

  Future<Booking> addBooking(Booking booking) async {
    return await _firestoreService.createBooking(booking);
  }

  Future<void> updateBooking(Booking booking) async {
    await _firestoreService.updateBooking(booking);
  }

  Future<void> deleteBooking(String id) async {
    await _firestoreService.deleteBooking(id);
  }
}
