// lib/services/attendance_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/attendance_model.dart';
import '../data/models/user_model.dart';

class AttendanceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Office location (set your office coordinates here)
  static const double officeLatitude = 28.6139; // Example: Delhi
  static const double officeLongitude = 77.2090;
  static const double officeRadiusMeters = 100; // 100 meters radius

  // Office timings
  static const int officeStartHour = 10; // 10:00 AM
  static const int officeStartMinute = 0;
  static const int lateThresholdHour = 10; // 10:30 AM
  static const int lateThresholdMinute = 30;
  static const int halfDayThresholdHour = 12; // 12:00 PM
  static const int halfDayThresholdMinute = 0;
  static const int officeEndHour = 18; // 6:00 PM
  static const int officeEndMinute = 0;
  static const int autoCheckoutHour = 18; // Auto checkout at 6:00 PM

  // Get today's attendance for a user
  Future<AttendanceModel?> getTodayAttendance(String userId) async {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final tomorrow = today.add(const Duration(days: 1));

    final querySnapshot = await _firestore
        .collection('attendance')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(today))
        .where('date', isLessThan: Timestamp.fromDate(tomorrow))
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null;
    }

    final doc = querySnapshot.docs.first;
    return AttendanceModel.fromMap(doc.data(), doc.id);
  }

  // Check if user is within office radius
  Future<bool> isWithinOfficeRadius(double latitude, double longitude) async {
    // You can implement actual distance calculation here
    // For now, returning true for development
    // In production, use Geolocator to calculate distance
    return true;
  }

  // Determine status based on check-in time
  String determineStatus(DateTime checkInTime) {
    final checkInHour = checkInTime.hour;
    final checkInMinute = checkInTime.minute;

    final lateThreshold = DateTime(
      checkInTime.year,
      checkInTime.month,
      checkInTime.day,
      lateThresholdHour,
      lateThresholdMinute,
    );

    final halfDayThreshold = DateTime(
      checkInTime.year,
      checkInTime.month,
      checkInTime.day,
      halfDayThresholdHour,
      halfDayThresholdMinute,
    );

    if (checkInTime.isAfter(halfDayThreshold)) {
      return 'half_day';
    } else if (checkInTime.isAfter(lateThreshold)) {
      return 'late';
    } else {
      return 'present';
    }
  }

  // Check-in
  Future<bool> checkIn({required String userId, required double latitude, required double longitude}) async {
    try {
      // Check if already checked in today
      final existingAttendance = await getTodayAttendance(userId);
      if (existingAttendance != null && existingAttendance.checkInTime != null) {
        throw Exception('Already checked in today');
      }

      // Check if within office radius
      final withinRadius = await isWithinOfficeRadius(latitude, longitude);
      if (!withinRadius) {
        throw Exception('You must be within office radius to check in');
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // Check if after 6:00 PM
      final endTime = DateTime(today.year, today.month, today.day, officeEndHour, officeEndMinute);
      if (now.isAfter(endTime)) {
        throw Exception('Check-in not allowed after 6:00 PM');
      }

      final status = determineStatus(now);

      final attendance = AttendanceModel(
        id: existingAttendance?.id ?? _firestore.collection('attendance').doc().id,
        userId: userId,
        date: today,
        checkInTime: now,
        checkOutTime: existingAttendance?.checkOutTime,
        status: status,
        checkInLatitude: latitude,
        checkInLongitude: longitude,
        createdAt: existingAttendance?.createdAt ?? now,
        updatedAt: now,
      );

      await _firestore.collection('attendance').doc(attendance.id).set(attendance.toMap());

      return true;
    } catch (e) {
      rethrow;
    }
  }

  // lib/services/attendance_service.dart - Add/Update these methods

  // Update checkOut method
  Future<bool> checkOut({required String userId, double? latitude, double? longitude}) async {
    try {
      final attendance = await getTodayAttendance(userId);

      if (attendance == null) {
        throw Exception('No check-in found for today');
      }

      if (attendance.checkOutTime != null) {
        throw Exception('Already checked out today');
      }

      final now = DateTime.now();
      bool isOutsideCheckout = false;

      // Check if checkout is outside office radius
      if (latitude != null && longitude != null) {
        final withinRadius = await isWithinOfficeRadius(latitude, longitude);
        isOutsideCheckout = !withinRadius;
      }

      final updatedAttendance = AttendanceModel(
        id: attendance.id,
        userId: userId,
        date: attendance.date,
        checkInTime: attendance.checkInTime,
        checkOutTime: now,
        status: attendance.status,
        checkInLatitude: attendance.checkInLatitude,
        checkInLongitude: attendance.checkInLongitude,
        checkOutLatitude: latitude,
        checkOutLongitude: longitude,
        isOutsideCheckout: isOutsideCheckout,
        createdAt: attendance.createdAt,
        updatedAt: now,
      );

      await _firestore.collection('attendance').doc(attendance.id).update(updatedAttendance.toMap());

      return true;
    } catch (e) {
      rethrow;
    }
  }

  // Add method to get attendance history for an employee
  Future<List<AttendanceModel>> getEmployeeAttendanceHistory(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection('attendance')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true);

      if (startDate != null) {
        query = query.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      if (endDate != null) {
        final endOfDay = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

        query = query.where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs.map((doc) {
        return AttendanceModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching history: $e');
      return [];
    }
  }

  // Add method to get all users (for admin)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final querySnapshot = await _firestore.collection('users').get();
      return querySnapshot.docs.map((doc) {
        return UserModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  // Add method to get today's attendance for all employees (for admin report)
  Future<List<AttendanceModel>> getTodayAttendanceForAll() async {
    try {
      final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
      final tomorrow = today.add(const Duration(days: 1));

      final querySnapshot = await _firestore
          .collection('attendance')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(today))
          .where('date', isLessThan: Timestamp.fromDate(tomorrow))
          .get();

      return querySnapshot.docs.map((doc) {
        return AttendanceModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching today attendance: $e');
      return [];
    }
  }

  // Add method to get attendance for a specific date range (for admin reports)
  Future<List<AttendanceModel>> getAttendanceByDate(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final querySnapshot = await _firestore
          .collection('attendance')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      return querySnapshot.docs.map((doc) {
        return AttendanceModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching attendance by date: $e');
      return [];
    }
  }

  // Add method to update attendance (for admin)
  Future<bool> updateAttendance(AttendanceModel attendance) async {
    try {
      await _firestore.collection('attendance').doc(attendance.id).update(attendance.toMap());
      return true;
    } catch (e) {
      print('Error updating attendance: $e');
      return false;
    }
  }

  // Auto checkout absent users at end of day
  Future<void> autoCheckoutAbsentUsers() async {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final endTime = DateTime(today.year, today.month, today.day, autoCheckoutHour, 0);

    final now = DateTime.now();
    if (now.isBefore(endTime)) return;

    // Get all users who checked in but not checked out
    final querySnapshot = await _firestore
        .collection('attendance')
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .where('checkOutTime', isEqualTo: null)
        .get();

    final batch = _firestore.batch();

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final checkInTime = (data['checkInTime'] as Timestamp).toDate();

      // If checked in but no checkout, auto checkout at 6:00 PM
      final autoCheckoutTime = DateTime(checkInTime.year, checkInTime.month, checkInTime.day, autoCheckoutHour, 0);

      batch.update(doc.reference, {
        'checkOutTime': Timestamp.fromDate(autoCheckoutTime),
        'updatedAt': Timestamp.fromDate(now),
      });
    }

    await batch.commit();
  }

  // Mark absent users
  Future<void> markAbsentUsers() async {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final endTime = DateTime(today.year, today.month, today.day, officeEndHour, officeEndMinute);

    final now = DateTime.now();
    if (now.isBefore(endTime)) return;

    // Get all users
    final usersSnapshot = await _firestore.collection('users').get();

    for (var userDoc in usersSnapshot.docs) {
      final attendance = await getTodayAttendance(userDoc.id);

      if (attendance == null || attendance.checkInTime == null) {
        // Create absent record
        final absentAttendance = AttendanceModel(
          id: _firestore.collection('attendance').doc().id,
          userId: userDoc.id,
          date: today,
          checkInTime: null,
          checkOutTime: null,
          status: 'absent',
          createdAt: now,
          updatedAt: now,
        );

        await _firestore.collection('attendance').doc(absentAttendance.id).set(absentAttendance.toMap());
      }
    }
  }
}
