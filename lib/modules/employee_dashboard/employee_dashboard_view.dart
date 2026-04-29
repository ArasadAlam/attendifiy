// lib/views/employee/employee_dashboard.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:attendify/modules/employee_dashboard/employee_dashboard_controller.dart';
import '../../controllers/app_controller.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';

class EmployeeDashboardView extends StatelessWidget {
  final controller = Get.put(EmployeeDashboardController());
  final appController = Get.find<AppController>();

  EmployeeDashboardView({super.key});

  final Color bgDark = const Color(0xff0b1220);
  final Color cardColor = Colors.white.withOpacity(0.06);
  final Color borderColor = Colors.white.withOpacity(0.08);

  final Gradient primaryGradient = const LinearGradient(
    colors: [Color(0xff6366f1), Color(0xff8b5cf6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  final Gradient dangerGradient = const LinearGradient(
    colors: [Color(0xffef4444), Color(0xffdc2626)],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.todayAttendance.value == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _buildWelcomeCard(),
                      const SizedBox(height: 12),
                      _buildTimeCard(),
                      const SizedBox(height: 12),
                      _buildStatusCard(),
                      const SizedBox(height: 12),
                      _buildWorkingHours(),
                      const SizedBox(height: 12),
                      _buildCheckTimes(),
                      const Spacer(),
                      _buildActionButton(),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ================= APP BAR =================

  Widget _buildAppBar() {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: primaryGradient,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Dashboard",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.history_rounded, color: Colors.white),
                  onPressed: () =>
                      Get.toNamed(AppRoutes.employeeHistory),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  onPressed: () async {
                    await Get.find<AuthService>().logout();
                    Get.offAllNamed('/login');
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // ================= GLASS CARD =================

  Widget glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: child,
        ),
      ),
    );
  }

  // ================= WELCOME =================

  Widget _buildWelcomeCard() {
    return glassCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: Colors.black,
            child: Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hello, ${appController.currentUser.value?.name ?? 'Employee'}",
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
              Text(
                appController.currentUser.value?.role?.toUpperCase() ??
                    "EMPLOYEE",
                style: const TextStyle(color: Colors.white54),
              ),
            ],
          )
        ],
      ),
    );
  }

  // ================= TIME =================

  Widget _buildTimeCard() {
    return glassCard(
      child: Column(
        children: [
          const Text("Current Time",
              style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 6),
          Obx(() {
            final time = controller.currentTime.value;
            return Text(
              "${time.hour}:${time.minute}:${time.second}",
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            );
          })
        ],
      ),
    );
  }

  // ================= STATUS =================

  Widget _buildStatusCard() {
    return glassCard(
      child: Column(
        children: [
          const Text("Status", style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 6),
          Obx(() {
            return Text(
              controller.getStatusText(),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            );
          })
        ],
      ),
    );
  }

  // ================= WORK HOURS =================

  Widget _buildWorkingHours() {
    return glassCard(
      child: Obx(() => Text(
        controller.workingHoursToday.value,
        style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.cyan),
      )),
    );
  }

  // ================= CHECK TIMES =================

  Widget _buildCheckTimes() {
    return glassCard(
      child: Column(
        children: [
          _row("Check In", controller.formattedCheckInTime),
          _row("Check Out", controller.formattedCheckOutTime),
        ],
      ),
    );
  }

  Widget _row(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white60)),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }

  // ================= BUTTON =================

  Widget _buildActionButton() {
    return Obx(() {
      final isCheckIn = !controller.isCheckedIn;

      return GestureDetector(
        onTap: controller.isCheckedIn
            ? controller.checkOut
            : controller.checkIn,
        child: Container(
          height: 120,
          width: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient:
            isCheckIn ? primaryGradient : dangerGradient,
          ),
          child: Center(
            child: Text(
              isCheckIn ? "CHECK-IN" : "CHECK-OUT",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      );
    });
  }
}