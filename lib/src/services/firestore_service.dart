import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import '../constants/firebase_collections.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String? uid = FirebaseAuth.instance.currentUser?.uid;

  Future<String> saveBooking(BookingModel booking) async {
    final ref = _db.collection(Collections.bookings).doc();
    final data = booking.toMap();
    data['id'] = ref.id;
    await ref.set(data);
    return ref.id;
  }

  Stream<List<BookingModel>> getUserBookings() {
    return _db
        .collection(Collections.bookings)
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
