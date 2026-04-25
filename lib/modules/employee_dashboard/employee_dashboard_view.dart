// lib/views/employee/employee_dashboard.dart
import 'package:attendify/modules/employee_dashboard/employee_dashboard_controller.dart';
import 'package:attendify/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/app_controller.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import 'employee_history.dart';

class EmployeeDashboardView extends StatelessWidget {
  final EmployeeDashboardController attendanceController = Get.put(EmployeeDashboardController());
  final AppController appController = Get.find();

  EmployeeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracker'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Get.toNamed(AppRoutes.employeeHistory);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Get.find<AuthService>().logout();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
      body: Obx(() {
        if (attendanceController.isLoading.value && attendanceController.todayAttendance.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, ${appController.currentUser.value?.name ?? 'Employee'}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Role: ${appController.currentUser.value?.role?.toUpperCase() ?? 'EMPLOYEE'}',
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Date and Time Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Today', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          Obx(
                            () => Text(
                              '${attendanceController.currentTime.value.day}/${attendanceController.currentTime.value.month}/${attendanceController.currentTime.value.year}',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Obx(
                        () => Text(
                          '${attendanceController.currentTime.value.hour.toString().padLeft(2, '0')}:${attendanceController.currentTime.value.minute.toString().padLeft(2, '0')}:${attendanceController.currentTime.value.second.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Status Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Current Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Obx(
                        () => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: attendanceController.getStatusColor().withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: attendanceController.getStatusColor()),
                          ),
                          child: Text(
                            attendanceController.getStatusText(),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: attendanceController.getStatusColor(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Working Hours Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Working Hours Today', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Obx(
                        () => Text(
                          attendanceController.workingHoursToday.value,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Check-in/out Times Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Check-in Time', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          Obx(
                            () => Text(
                              attendanceController.formattedCheckInTime,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Check-out Time', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          Obx(
                            () => Text(
                              attendanceController.formattedCheckOutTime,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Action Button
              Obx(() {
                if (attendanceController.isCheckedOut) {
                  return const Center(
                    child: Column(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 64),
                        SizedBox(height: 8),
                        Text('You have completed your day', style: TextStyle(fontSize: 16, color: Colors.green)),
                      ],
                    ),
                  );
                } else if (attendanceController.isCheckedIn) {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: attendanceController.isLoading.value ? null : attendanceController.checkOut,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: attendanceController.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Check Out', style: TextStyle(fontSize: 18)),
                    ),
                  );
                } else {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: attendanceController.isLoading.value ? null : attendanceController.checkIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: attendanceController.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Check In', style: TextStyle(fontSize: 18)),
                    ),
                  );
                }
              }),
            ],
          ),
        );
      }),
    );
  }
}
