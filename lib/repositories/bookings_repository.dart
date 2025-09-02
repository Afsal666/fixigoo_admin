import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class BookingsRepository {
  BookingsRepository(this._firestoreService);
  final FirestoreService _firestoreService;


// 📌 Add booking (new raw method — no need to construct Booking outside)
  Future<Booking> createBooking({
    required String userId,
    required String providerId,
    required String serviceId,
    required String subcategoryId,
    required String date,
    required String time,
    required double amount,
  }) async {
    return await _firestoreService.createBooking(
      userId: userId,
      providerId: providerId,
      serviceId: serviceId,
      subcategoryId: subcategoryId,
      date: date,
      time: time,
      amount: amount,
    );
  }

  Future<void> updateBooking(Booking booking) async {
    await _firestoreService.updateBooking(booking);
  }

  Future<void> deleteBooking(String id) async {
    await _firestoreService.deleteBooking(id);
  }

  Future<List<Booking>> getBookings({
    String? userId,
    String? providerId,
    String? status,
    String? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await _firestoreService.listBookings(
      userId: userId,
      providerId: providerId,
      status: status,
      paymentStatus: paymentStatus,
      startDate: startDate,
      endDate: endDate,
    );
  }


  Future<Booking?> getBookingById(String id) async {
    return await _firestoreService.getBooking(id);
  }



}
