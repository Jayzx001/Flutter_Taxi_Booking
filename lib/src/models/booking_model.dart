// lib/src/models/booking_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  String? id;
  final String userId;
  final String type;
  final String vehicleType;
  final String fromLocation;
  final String? toLocation;
  final DateTime date;
  final String time;
  final String? duration;
  String paymentMethod; // NOT final — can update in Payment
  String status; // NOT final — can update on Pay
  final double totalAmount;
  final String currency = 'INR';

  BookingModel({
    this.id,
    required this.userId,
    required this.type,
    required this.vehicleType,
    required this.fromLocation,
    this.toLocation,
    required this.date,
    required this.time,
    this.duration,
    this.paymentMethod = 'cash', // Default
    this.status = 'pending', // Default
    required this.totalAmount,
  });

  factory BookingModel.fromMap(String id, Map<String, dynamic> map) {
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      vehicleType: map['vehicleType'] ?? '',
      fromLocation: map['fromLocation'] ?? '',
      toLocation: map['toLocation'],
      date: map['date'] != null
          ? (map['date'] as Timestamp).toDate()
          : DateTime.now(),
      time: map['time'] ?? '',
      duration: map['duration'],
      paymentMethod: map['paymentMethod'] ?? 'cash',
      status: map['status'] ?? 'pending',
      totalAmount: map['totalAmount'] != null
          ? (map['totalAmount'] as num).toDouble()
          : 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'vehicleType': vehicleType,
      'fromLocation': fromLocation,
      'toLocation': toLocation,
      'date': Timestamp.fromDate(date),
      'time': time,
      'duration': duration,
      'paymentMethod': paymentMethod,
      'status': status,
      'totalAmount': totalAmount,
      'currency': currency,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
