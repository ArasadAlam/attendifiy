// lib/controllers/attendance_controller.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

import '../../controllers/app_controller.dart';
import '../../data/models/attendance_model.dart';
import '../../services/attendance_service.dart';
import '../../services/location_service.dart';

class EmployeeDashboardController extends GetxController {
  final AttendanceService _attendanceService = AttendanceService();
  final LocationService _locationService = LocationService();
  final AppController _appController = Get.find();

  var todayAttendance = Rxn<AttendanceModel>();
  var isLoading = false.obs;
  var currentTime = DateTime.now().obs;
  var workingHoursToday = '0h 0m'.obs;

  @override
  void onInit() {
    super.onInit();

    // location setup..
    initLocationSetup();

    fetchTodayAttendance();
    startTimeUpdates();
  }

  Future<void> initLocationSetup() async {
    try {
      /// 🔹 Step 1: Check permission..
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied) {
          Get.snackbar(
            "Permission Required",
            "Location permission is required for attendance",
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
      }

      /// 🔹 Step 2: Permanently denied
      if (permission == LocationPermission.deniedForever) {
        Get.defaultDialog(
          title: "Permission Required",
          middleText:
          "Location permission permanently denied.\nEnable it from settings.",
          textConfirm: "Open Settings",
          textCancel: "Cancel",
          onConfirm: () {
            Geolocator.openAppSettings();
            Get.back();
          },
        );
        return;
      }

      /// 🔹 Step 3: Check GPS ON/OFF
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.defaultDialog(
          title: "Enable Location",
          middleText: "Please enable location services (GPS) to continue.",
          textConfirm: "Enable",
          textCancel: "Cancel",
          onConfirm: () async {
            await Geolocator.openLocationSettings();
            Get.back();
          },
        );
        return;
      }

      /// ✅ Done (No location fetch here)
    } catch (e) {
      print("Location setup error: $e");
    }
  }

  void startTimeUpdates() {
    Future.delayed(const Duration(seconds: 1), () {
      if (Get.isRegistered<EmployeeDashboardController>()) {
        currentTime.value = DateTime.now();
        updateWorkingHours();
        startTimeUpdates();
      }
    });
  }

  void updateWorkingHours() {
    if (todayAttendance.value != null && todayAttendance.value!.checkInTime != null) {
      workingHoursToday.value = todayAttendance.value!.formattedWorkingHours;
    } else {
      workingHoursToday.value = '0h 0m';
    }
  }

  Future<void> fetchTodayAttendance() async {
    isLoading.value = true;
    try {
      final userId = _appController.currentUser.value?.id;
      if (userId != null) {
        todayAttendance.value = await _attendanceService.getTodayAttendance(userId);
        updateWorkingHours();

        // Auto refresh every minute if Checked-in..
        if (todayAttendance.value?.status != "not_checked_in") {
          Future.delayed(const Duration(minutes: 1), () {
            if (Get.isRegistered<EmployeeDashboardController>()) {
              fetchTodayAttendance();
            }
          });
        }
      }
    } catch (e) {
      print('Error fetching attendance: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkIn() async {
    try {
      isLoading.value = true;

      // Get current location
      final position = await _locationService.getCurrentLocation();

      final userId = _appController.currentUser.value?.id;
      if (userId == null) throw Exception('User not found');

      await _attendanceService.checkIn(userId: userId, latitude: position.latitude, longitude: position.longitude);

      await fetchTodayAttendance();
      Get.snackbar('Success', 'Checked in successfully', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkOut() async {
    try {
      isLoading.value = true;

      Position? position;
      try {
        position = await _locationService.getCurrentLocation();
      } catch (e) {
        // Location permission denied or disabled, continue without location
        print('Location error: $e');
      }

      final userId = _appController.currentUser.value?.id;
      if (userId == null) throw Exception('User not found');

      await _attendanceService.checkOut(userId: userId, latitude: position?.latitude, longitude: position?.longitude);

      await fetchTodayAttendance();
      Get.snackbar('Success', 'Checked out successfully', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  String getStatusText() {
    if (todayAttendance.value == null) return 'Not Checked In';

    final status = todayAttendance.value!.status;
    switch (status) {
      case 'present':
        return 'Present';
      case 'late':
        return 'Late';
      case 'half_day':
        return 'Half Day';
      case 'absent':
        return 'Absent';
      default:
        return 'Not Checked In';
    }
  }

  Color getStatusColor() {
    if (todayAttendance.value == null) return Colors.grey;

    final status = todayAttendance.value!.status;
    switch (status) {
      case 'present':
        return Colors.green;
      case 'late':
        return Colors.orange;
      case 'half_day':
        return Colors.amber;
      case 'absent':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  bool get isCheckedIn {
    return todayAttendance.value != null && todayAttendance.value!.checkInTime != null;
  }

  bool get isCheckedOut {
    return todayAttendance.value != null && todayAttendance.value!.checkOutTime != null;
  }

  String get formattedCheckInTime {
    if (todayAttendance.value?.checkInTime == null) return '--:--';
    final time = todayAttendance.value!.checkInTime!;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String get formattedCheckOutTime {
    if (todayAttendance.value?.checkOutTime == null) return '--:--';
    final time = todayAttendance.value!.checkOutTime!;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
