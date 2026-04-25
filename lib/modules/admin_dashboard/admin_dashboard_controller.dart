// lib/controllers/admin_controller.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/attendance_model.dart';
import '../../data/models/user_model.dart';
import '../../services/attendance_service.dart';
import '../../services/user_service.dart';

class AdminDashboardController extends GetxController {
  final AttendanceService _attendanceService = AttendanceService();
  final UserService _userService = UserService();

  var allEmployees = <UserModel>[].obs;
  var todayAttendanceList = <AttendanceModel>[].obs;
  var selectedDate = DateTime.now().obs;
  var isLoading = false.obs;
  var selectedEmployee = Rxn<UserModel>();
  var employeeHistory = <AttendanceModel>[].obs;

  // Report statistics
  var totalEmployees = 0.obs;
  var presentCount = 0.obs;
  var lateCount = 0.obs;
  var halfDayCount = 0.obs;
  var notCheckedInCount = 0.obs;
  var absentCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    await Future.wait([loadAllEmployees(), loadTodayAttendance()]);
  }

  Future<void> loadAllEmployees() async {
    try {
      isLoading.value = true;
      final employees = await _attendanceService.getAllUsers();
      allEmployees.value = employees.where((e) => e.role == 'employee').toList();
      totalEmployees.value = allEmployees.length;
    } catch (e) {
      print('Error loading employees: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadTodayAttendance() async {
    try {
      isLoading.value = true;
      final attendanceList = await _attendanceService.getTodayAttendanceForAll();
      todayAttendanceList.value = attendanceList;
      calculateStatistics();
    } catch (e) {
      print('Error loading today attendance: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadAttendanceByDate(DateTime date) async {
    try {
      isLoading.value = true;
      selectedDate.value = date;
      final attendanceList = await _attendanceService.getAttendanceByDate(date);
      todayAttendanceList.value = attendanceList;
      calculateStatistics();
    } catch (e) {
      print('Error loading attendance by date: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void calculateStatistics() {
    presentCount.value = todayAttendanceList.where((a) => a.status == 'present').length;
    lateCount.value = todayAttendanceList.where((a) => a.status == 'late').length;
    halfDayCount.value = todayAttendanceList.where((a) => a.status == 'half_day').length;
    absentCount.value = todayAttendanceList.where((a) => a.status == 'absent').length;

    // Employees who have no attendance record or not checked in
    final employeeIdsWithAttendance = todayAttendanceList.map((a) => a.userId).toList();
    notCheckedInCount.value = allEmployees.where((e) => !employeeIdsWithAttendance.contains(e.id)).length;
  }

  Future<void> loadEmployeeHistory(UserModel employee) async {
    try {
      isLoading.value = true;
      selectedEmployee.value = employee;
      final history = await _attendanceService.getEmployeeAttendanceHistory(employee.id);
      employeeHistory.value = history;
    } catch (e) {
      print('Error loading employee history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateEmployeeAttendance(AttendanceModel attendance) async {
    try {
      isLoading.value = true;
      final success = await _attendanceService.updateAttendance(attendance);
      if (success) {
        Get.snackbar('Success', 'Attendance updated successfully');
        await loadDashboardData();
        if (selectedEmployee.value != null) {
          await loadEmployeeHistory(selectedEmployee.value!);
        }
      } else {
        Get.snackbar('Error', 'Failed to update attendance');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  String getStatusText(String status) {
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

  Color getStatusColor(String status) {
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
}
