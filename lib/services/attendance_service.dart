// lib/services/attendance_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/attendance_model.dart';
import '../data/models/user_model.dart';

class AttendanceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // =========================
  // 📍 OFFICE CONFIG
  // =========================

  static const double officeLatitude = 28.6139;
  static const double officeLongitude = 77.2090;
  static const double officeRadiusMeters = 100;

  // =========================
  // 🕒 OFFICE TIMINGS
  // =========================

  static const int officeStartHour = 10;
  static const int officeStartMinute = 0;

  static const int lateThresholdHour = 10;
  static const int lateThresholdMinute = 30;

  static const int halfDayThresholdHour = 12;
  static const int halfDayThresholdMinute = 0;

  static const int officeEndHour = 18;
  static const int officeEndMinute = 0;

  static const int autoCheckoutHour = 18;

  // =========================
  // 📅 GET TODAY ATTENDANCE
  // =========================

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

    if (querySnapshot.docs.isEmpty) return null;

    final doc = querySnapshot.docs.first;
    return AttendanceModel.fromMap(doc.data(), doc.id);
  }

  // =========================
  // 📍 LOCATION CHECK
  // =========================

  Future<bool> isWithinOfficeRadius(double latitude, double longitude) async {
    // TODO: Implement actual distance logic (Geolocator)
    return true;
  }

  // =========================
  // ⏱️ STATUS LOGIC
  // =========================

  String determineStatus(DateTime checkInTime) {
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

  // =========================
  // ✅ CHECK-IN
  // =========================

  Future<bool> checkIn({
    required String userId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final existingAttendance = await getTodayAttendance(userId);

      if (existingAttendance != null && existingAttendance.checkInTime != null) {
        throw Exception('Already checked in today');
      }

      final withinRadius = await isWithinOfficeRadius(latitude, longitude);
      if (!withinRadius) {
        throw Exception('You must be within office radius to check in');
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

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

  // =========================
  // 🔴 CHECK-OUT
  // =========================

  Future<bool> checkOut({
    required String userId,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final attendance = await getTodayAttendance(userId);

      if (attendance == null) throw Exception('No check-in found for today');
      if (attendance.checkOutTime != null) throw Exception('Already checked out today');

      final now = DateTime.now();
      bool isOutsideCheckout = false;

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

  // =========================
  // 📊 EMPLOYEE HISTORY
  // =========================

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

      return querySnapshot.docs
          .map((doc) => AttendanceModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error fetching history: $e');
      return [];
    }
  }

  // =========================
  // 👥 GET ALL USERS
  // =========================

  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  // =========================
  // 📅 TODAY ALL ATTENDANCE
  // =========================

  Future<List<AttendanceModel>> getTodayAttendanceForAll() async {
    try {
      final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
      final tomorrow = today.add(const Duration(days: 1));

      final snapshot = await _firestore
          .collection('attendance')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(today))
          .where('date', isLessThan: Timestamp.fromDate(tomorrow))
          .get();

      return snapshot.docs.map((doc) => AttendanceModel.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      print('Error fetching today attendance: $e');
      return [];
    }
  }

  // =========================
  // 📆 SINGLE DATE ATTENDANCE
  // =========================

  Future<List<AttendanceModel>> getAttendanceByDate(DateTime date) async {
    try {
      final start = DateTime(date.year, date.month, date.day);
      final end = start.add(const Duration(days: 1));

      final snapshot = await _firestore
          .collection('attendance')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThan: Timestamp.fromDate(end))
          .get();

      return snapshot.docs.map((doc) => AttendanceModel.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      print('Error fetching attendance by date: $e');
      return [];
    }
  }

  // =========================
  // ✅ NEW: DATE RANGE REPORT
  // =========================

  Future<List<AttendanceModel>> getAttendanceByDateRange(
      DateTime start,
      DateTime end,
      ) async {
    try {
      final snapshot = await _firestore
          .collection('attendance')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return AttendanceModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching attendance by range: $e');
      return [];
    }
  }

  // =========================
  // ✏️ UPDATE ATTENDANCE
  // =========================

  Future<bool> updateAttendance(AttendanceModel attendance) async {
    try {
      await _firestore.collection('attendance').doc(attendance.id).update(attendance.toMap());
      return true;
    } catch (e) {
      print('Error updating attendance: $e');
      return false;
    }
  }

  // =========================
  // 🔄 AUTO CHECKOUT
  // =========================

  Future<void> autoCheckoutAbsentUsers() async {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final endTime = DateTime(today.year, today.month, today.day, autoCheckoutHour);

    if (DateTime.now().isBefore(endTime)) return;

    final snapshot = await _firestore
        .collection('attendance')
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .where('checkOutTime', isEqualTo: null)
        .get();

    final batch = _firestore.batch();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final checkInTime = (data['checkInTime'] as Timestamp).toDate();

      final autoTime = DateTime(
        checkInTime.year,
        checkInTime.month,
        checkInTime.day,
        autoCheckoutHour,
      );

      batch.update(doc.reference, {
        'checkOutTime': Timestamp.fromDate(autoTime),
        'updatedAt': Timestamp.now(),
      });
    }

    await batch.commit();
  }

  // =========================
  // ❌ MARK ABSENT
  // =========================

  Future<void> markAbsentUsers() async {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final endTime = DateTime(today.year, today.month, today.day, officeEndHour);

    if (DateTime.now().isBefore(endTime)) return;

    final usersSnapshot = await _firestore.collection('users').get();

    for (var user in usersSnapshot.docs) {
      final attendance = await getTodayAttendance(user.id);

      if (attendance == null || attendance.checkInTime == null) {
        final now = DateTime.now();

        final absent = AttendanceModel(
          id: _firestore.collection('attendance').doc().id,
          userId: user.id,
          date: today,
          checkInTime: null,
          checkOutTime: null,
          status: 'absent',
          createdAt: now,
          updatedAt: now,
        );

        await _firestore.collection('attendance').doc(absent.id).set(absent.toMap());
      }
    }
  }
}