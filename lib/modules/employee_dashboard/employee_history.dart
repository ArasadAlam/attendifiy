// lib/views/employee/employee_history.dart
import 'package:attendify/controllers/app_controller.dart';
import 'package:attendify/modules/employee_dashboard/employee_dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/attendance_service.dart';
import '../../data/models/attendance_model.dart';

class EmployeeHistory extends StatefulWidget {
  const EmployeeHistory({super.key});

  @override
  State<EmployeeHistory> createState() => _EmployeeHistoryState();
}

class _EmployeeHistoryState extends State<EmployeeHistory> {
  final EmployeeDashboardController attendanceController = Get.find();
  final AttendanceService _attendanceService = AttendanceService();
  final AppController appController = Get.find();

  var historyList = <AttendanceModel>[].obs;
  var isLoading = false.obs;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    isLoading.value = true;
    final userId = appController.currentUser.value?.id;
    if (userId != null) {
      final history = await _attendanceService.getEmployeeAttendanceHistory(userId);
      historyList.value = history;
    }
    isLoading.value = false;
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attendance History'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (isLoading.value && historyList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (historyList.isEmpty) {
          return const Center(child: Text('No attendance records found'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: historyList.length,
          itemBuilder: (context, index) {
            final attendance = historyList[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${attendance.date.day}/${attendance.date.month}/${attendance.date.year}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Chip(
                          label: Text(getStatusText(attendance.status)),
                          backgroundColor: getStatusColor(attendance.status).withOpacity(0.2),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Check In', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                attendance.checkInTime != null ? _formatTime(attendance.checkInTime!) : '--:--',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Check Out', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                attendance.checkOutTime != null ? _formatTime(attendance.checkOutTime!) : '--:--',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Working Hours', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                attendance.formattedWorkingHours,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (attendance.isOutsideCheckout)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('⚠️ Outside Checkout', style: TextStyle(color: Colors.red, fontSize: 12)),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
