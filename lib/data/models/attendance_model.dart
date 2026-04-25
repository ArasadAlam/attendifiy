// lib/data/models/attendance_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

// lib/data/models/attendance_model.dart
class AttendanceModel {
  final String id;
  final String userId;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String status; // 'not_checked_in', 'present', 'late', 'half_day', 'absent'
  final double? checkInLatitude;
  final double? checkInLongitude;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final bool isOutsideCheckout; // New field
  final DateTime createdAt;
  final DateTime updatedAt;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.isOutsideCheckout = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map, String id) {
    return AttendanceModel(
      id: id,
      userId: map['userId'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      checkInTime: map['checkInTime'] != null ? (map['checkInTime'] as Timestamp).toDate() : null,
      checkOutTime: map['checkOutTime'] != null ? (map['checkOutTime'] as Timestamp).toDate() : null,
      status: map['status'] ?? 'not_checked_in',
      checkInLatitude: map['checkInLatitude']?.toDouble(),
      checkInLongitude: map['checkInLongitude']?.toDouble(),
      checkOutLatitude: map['checkOutLatitude']?.toDouble(),
      checkOutLongitude: map['checkOutLongitude']?.toDouble(),
      isOutsideCheckout: map['isOutsideCheckout'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'checkInTime': checkInTime != null ? Timestamp.fromDate(checkInTime!) : null,
      'checkOutTime': checkOutTime != null ? Timestamp.fromDate(checkOutTime!) : null,
      'status': status,
      'checkInLatitude': checkInLatitude,
      'checkInLongitude': checkInLongitude,
      'checkOutLatitude': checkOutLatitude,
      'checkOutLongitude': checkOutLongitude,
      'isOutsideCheckout': isOutsideCheckout,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  double get workingHours {
    if (checkInTime == null) return 0;
    final endTime = checkOutTime ?? DateTime.now();
    return endTime.difference(checkInTime!).inMinutes / 60.0;
  }

  String get formattedWorkingHours {
    if (checkInTime == null) return '0h 0m';
    final endTime = checkOutTime ?? DateTime.now();
    final difference = endTime.difference(checkInTime!);
    final hours = difference.inHours;
    final minutes = difference.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }
}