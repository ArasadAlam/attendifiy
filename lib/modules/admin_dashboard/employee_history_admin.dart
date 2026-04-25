// lib/views/admin/employee_history_screen.dart
import 'package:attendify/modules/admin_dashboard/admin_dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/user_model.dart';
import '../../data/models/attendance_model.dart';
import 'edit_attendance_dialog.dart';

class EmployeeHistoryAdmin extends StatelessWidget {
  EmployeeHistoryAdmin({super.key}) {
    // Get employee from arguments and load history immediately
    final employee = Get.arguments as UserModel;
    final adminController = Get.find<AdminDashboardController>();
    adminController.selectedEmployee.value = employee;
    adminController.loadEmployeeHistory(employee);
  }

  @override
  Widget build(BuildContext context) {
    final AdminDashboardController adminController = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text('${adminController.selectedEmployee.value?.name ?? 'Employee'} - History')),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (adminController.selectedEmployee.value != null) {
                adminController.loadEmployeeHistory(adminController.selectedEmployee.value!);
              }
            },
          ),
        ],
      ),
      body: Obx(() {
        if (adminController.isLoading.value && adminController.employeeHistory.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Loading history...')],
            ),
          );
        }

        if (adminController.employeeHistory.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No attendance records found'),
                SizedBox(height: 8),
                Text('No check-in/out records for this employee', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: adminController.employeeHistory.length,
          itemBuilder: (context, index) {
            final attendance = adminController.employeeHistory[index];
            return _buildHistoryCard(attendance, adminController);
          },
        );
      }),
    );
  }

  Widget _buildHistoryCard(AttendanceModel attendance, AdminDashboardController adminController) {
    final isToday =
        attendance.date.year == DateTime.now().year &&
        attendance.date.month == DateTime.now().month &&
        attendance.date.day == DateTime.now().day;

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
                Row(
                  children: [
                    Text(
                      '${attendance.date.day}/${attendance.date.month}/${attendance.date.year}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    if (isToday)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(12)),
                        child: const Text('Today', style: TextStyle(color: Colors.white, fontSize: 10)),
                      ),
                  ],
                ),
                Row(
                  children: [
                    Chip(
                      label: Text(adminController.getStatusText(attendance.status)),
                      backgroundColor: adminController.getStatusColor(attendance.status).withOpacity(0.2),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => _showEditDialog(attendance, adminController),
                      color: Colors.blue,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Check In', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        attendance.checkInTime != null ? _formatTime(attendance.checkInTime!) : '--:--',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (attendance.isOutsideCheckout)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  '⚠️ Outside Checkout',
                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(AttendanceModel attendance, AdminDashboardController adminController) {
    showDialog(
      context: Get.context!,
      builder: (context) => EditAttendanceDialog(
        attendance: attendance,
        onSave: (updatedAttendance) async {
          await adminController.updateEmployeeAttendance(updatedAttendance);
        },
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
