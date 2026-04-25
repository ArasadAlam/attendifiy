// lib/views/admin/admin_dashboard.dart
import 'package:attendify/modules/admin_dashboard/admin_dashboard_controller.dart';
import 'package:attendify/modules/admin_dashboard/employee_history_admin.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/app_controller.dart';
import '../../data/models/attendance_model.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';

class AdminDashboardView extends StatelessWidget {
  final AdminDashboardController adminController = Get.put(AdminDashboardController());
  final AppController appController = Get.find();

  AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => adminController.loadDashboardData()),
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
        if (adminController.isLoading.value && adminController.allEmployees.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Selector
              _buildDateSelector(),
              const SizedBox(height: 20),

              // Statistics Cards
              _buildStatisticsCards(),
              const SizedBox(height: 20),

              // Report Title
              const Text('Today\'s Report', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              // Employees List
              _buildEmployeesList(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDateSelector() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                final newDate = adminController.selectedDate.value.subtract(const Duration(days: 1));
                adminController.loadAttendanceByDate(newDate);
              },
            ),
            Text(
              '${adminController.selectedDate.value.day}/${adminController.selectedDate.value.month}/${adminController.selectedDate.value.year}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                final newDate = adminController.selectedDate.value.add(const Duration(days: 1));
                if (newDate.isBefore(DateTime.now().add(const Duration(days: 1)))) {
                  adminController.loadAttendanceByDate(newDate);
                }
              },
            ),
            const SizedBox(width: 10),
            if (adminController.selectedDate.value != DateTime.now())
              ElevatedButton(
                onPressed: () => adminController.loadAttendanceByDate(DateTime.now()),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text('Today'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Total Employees', adminController.totalEmployees.value, Colors.blue),
        _buildStatCard('Present', adminController.presentCount.value, Colors.green),
        _buildStatCard('Late', adminController.lateCount.value, Colors.orange),
        _buildStatCard('Half Day', adminController.halfDayCount.value, Colors.amber),
        _buildStatCard('Not Checked In', adminController.notCheckedInCount.value, Colors.grey),
        _buildStatCard('Absent', adminController.absentCount.value, Colors.red),
      ],
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Card(
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.9), color],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                count.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // In admin_dashboard.dart - Update the onTap in ListTile

  // lib/views/admin/admin_dashboard.dart (Updated navigation part)

  Widget _buildEmployeesList() {
    return Obx(
      () => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: adminController.allEmployees.length,
        itemBuilder: (context, index) {
          final employee = adminController.allEmployees[index];
          final attendance = adminController.todayAttendanceList.firstWhere(
            (a) => a.userId == employee.id,
            orElse: () => AttendanceModel(
              id: '',
              userId: employee.id,
              date: adminController.selectedDate.value,
              status: 'not_checked_in',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: adminController.getStatusColor(attendance.status),
                child: Text(employee.name[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
              ),
              title: Text(employee.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(employee.email),
                  if (attendance.checkInTime != null)
                    Text(
                      'In: ${_formatTime(attendance.checkInTime!)} | Out: ${attendance.checkOutTime != null ? _formatTime(attendance.checkOutTime!) : "--:--"}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  if (attendance.isOutsideCheckout)
                    const Text(
                      'Outside Checkout',
                      style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
              trailing: Chip(
                label: Text(adminController.getStatusText(attendance.status)),
                backgroundColor: adminController.getStatusColor(attendance.status).withOpacity(0.2),
              ),
              onTap: () {
                // Navigate with arguments
                Get.toNamed(AppRoutes.employeeHistoryAdmin, arguments: employee);
              },
            ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
