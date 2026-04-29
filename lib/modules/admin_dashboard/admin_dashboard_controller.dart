import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/attendance_model.dart';
import '../../data/models/user_model.dart';
import '../../services/attendance_service.dart';
import '../admin_dashboard/report_detail_view.dart';

class AdminDashboardController extends GetxController {
  final AttendanceService _attendanceService = AttendanceService();

  // =========================
  // 🔹 STATE VARIABLES
  // =========================

  final isLoading = false.obs;

  final selectedDate = DateTime.now().obs;
  final selectedReportType = "daily".obs;

  final selectedYear = DateTime.now().year.obs;
  final selectedMonth = DateTime.now().month.obs;

  final isTodayMode = true.obs;

  final allEmployees = <UserModel>[].obs;
  final attendanceList = <AttendanceModel>[].obs;

  final selectedEmployee = Rxn<UserModel>();
  final employeeHistory = <AttendanceModel>[].obs;

  // =========================
  // 🔹 REPORT STATS
  // =========================

  final totalEmployees = 0.obs;
  final presentCount = 0.obs;
  final lateCount = 0.obs;
  final halfDayCount = 0.obs;
  final absentCount = 0.obs;
  final notCheckedInCount = 0.obs;

  // =========================
  // 🔹 LIFECYCLE
  // =========================

  @override
  void onInit() {
    super.onInit();
    initializeDashboard();
  }

  Future<void> initializeDashboard() async {
    await enableTodayMode();
    await loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;

      await loadAllEmployees();
      await loadAttendanceData();
    } catch (e) {
      debugPrint("Dashboard load error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // 🔥 MODE SWITCH (NEW CLEAN)
  // =========================

  Future<void> setDailyMode() async {
    final today = DateTime.now();

    selectedReportType.value = "daily";
    selectedDate.value = DateTime(today.year, today.month, today.day);

    isTodayMode.value = true;

    await loadAttendanceData();
  }

  Future<void> setMonthlyMode() async {
    selectedReportType.value = "monthly";
    isTodayMode.value = false;

    await loadAttendanceData();
  }

  // =========================
  // 🔹 TODAY MODE
  // =========================

  Future<void> enableTodayMode() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    isTodayMode.value = true;
    selectedReportType.value = "daily";

    selectedDate.value = today;
    selectedMonth.value = today.month;
    selectedYear.value = today.year;
  }

  // =========================
  // 🔹 LOAD EMPLOYEES
  // =========================

  Future<void> loadAllEmployees() async {
    try {
      final employees = await _attendanceService.getAllUsers();

      allEmployees.value =
          employees.where((e) => e.role == 'employee').toList();

      totalEmployees.value = allEmployees.length;
    } catch (e) {
      debugPrint('Error loading employees: $e');
    }
  }

  // =========================
  // 🔹 LOAD ATTENDANCE DATA
  // =========================

  Future<void> loadAttendanceData() async {
    try {
      DateTime start;
      DateTime end;

      if (selectedReportType.value == "daily") {
        start = DateTime(
          selectedDate.value.year,
          selectedDate.value.month,
          selectedDate.value.day,
        );
        end = start.add(const Duration(days: 1));
      } else {
        start = DateTime(
          selectedYear.value,
          selectedMonth.value,
          1,
        );

        end = DateTime(
          selectedYear.value,
          selectedMonth.value + 1,
          1,
        );
      }

      final rawList =
      await _attendanceService.getAttendanceByDateRange(start, end);

      // 👉 Latest record per user
      final Map<String, AttendanceModel> latestMap = {};

      for (var record in rawList) {
        final existing = latestMap[record.userId];

        if (existing == null || record.date.isAfter(existing.date)) {
          latestMap[record.userId] = record;
        }
      }

      attendanceList.value = latestMap.values.toList();

      calculateStatistics();
    } catch (e) {
      debugPrint("Error loading attendance: $e");
    }
  }

  // =========================
  // 🔹 DATE CHANGE
  // =========================

  Future<void> loadAttendanceByDate(DateTime date) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);

    selectedDate.value = normalizedDate;

    final now = DateTime.now();

    isTodayMode.value =
        normalizedDate.year == now.year &&
            normalizedDate.month == now.month &&
            normalizedDate.day == now.day;

    selectedReportType.value = "daily";

    await loadAttendanceData();
  }

  // =========================
  // 🔹 CHANGE MONTH
  // =========================

  Future<void> changeMonth(int month) async {
    selectedMonth.value = month;

    await setMonthlyMode();
  }

  // =========================
  // 🔹 CHANGE REPORT TYPE
  // =========================

  Future<void> changeReportType(String type) async {
    if (type == "daily") {
      await setDailyMode();
    } else {
      await setMonthlyMode();
    }
  }

  // =========================
  // 🔹 YEAR PICKER
  // =========================

  Future<void> pickYear(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(selectedYear.value),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null) {
      selectedYear.value = picked.year;

      if (selectedReportType.value == "monthly") {
        await loadAttendanceData();
      }
    }
  }

  // =========================
  // 🔹 EMPLOYEE HISTORY
  // =========================

  Future<void> loadEmployeeHistory(UserModel employee) async {
    try {
      isLoading.value = true;

      selectedEmployee.value = employee;

      final history = await _attendanceService
          .getEmployeeAttendanceHistory(employee.id);

      history.sort((a, b) => b.date.compareTo(a.date));

      employeeHistory.value = history;
    } catch (e) {
      debugPrint("Error loading history: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // 🔹 UPDATE ATTENDANCE
  // =========================

  Future<void> updateEmployeeAttendance(
      AttendanceModel updatedAttendance) async {
    try {
      isLoading.value = true;

      await _attendanceService.updateAttendance(updatedAttendance);

      if (selectedEmployee.value != null) {
        await loadEmployeeHistory(selectedEmployee.value!);
      }

      await loadAttendanceData();

      Get.snackbar("Success", "Attendance updated successfully");
    } catch (e) {
      Get.snackbar("Error", "Failed to update attendance");
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // 🔹 STATISTICS
  // =========================

  void calculateStatistics() {
    presentCount.value =
        attendanceList.where((a) => a.status == 'present').length;

    lateCount.value =
        attendanceList.where((a) => a.status == 'late').length;

    halfDayCount.value =
        attendanceList.where((a) => a.status == 'half_day').length;

    absentCount.value =
        attendanceList.where((a) => a.status == 'absent').length;

    final attendedIds = attendanceList.map((e) => e.userId).toSet();

    notCheckedInCount.value =
        allEmployees.where((e) => !attendedIds.contains(e.id)).length;
  }

  // =========================
  // 🔹 FILTER NAVIGATION
  // =========================

  void openFilteredList(String type) {
    List<AttendanceModel> filtered = [];

    switch (type) {
      case "Present":
        filtered =
            attendanceList.where((e) => e.status == 'present').toList();
        break;

      case "Late":
        filtered =
            attendanceList.where((e) => e.status == 'late').toList();
        break;

      case "Half Day":
        filtered =
            attendanceList.where((e) => e.status == 'half_day').toList();
        break;

      case "Absent":
        filtered =
            attendanceList.where((e) => e.status == 'absent').toList();
        break;

      case "Not Checked In":
        final ids = attendanceList.map((e) => e.userId).toSet();

        filtered = allEmployees
            .where((e) => !ids.contains(e.id))
            .map((e) => AttendanceModel(
          id: '',
          userId: e.id,
          date: selectedDate.value,
          status: 'not_checked_in',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ))
            .toList();
        break;

      default:
        filtered = attendanceList;
    }

    Get.to(() => ReportDetailView(
      list: filtered,
      title: type,
      allEmployees: allEmployees,
    ));
  }

  // =========================
  // 🔹 HELPERS
  // =========================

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