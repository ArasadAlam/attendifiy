import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/app_controller.dart';
import 'employee_dashboard_controller.dart';

class EmployeeDashboardView extends GetView<EmployeeDashboardController> {
  EmployeeDashboardView({super.key});

  final appController = Get.find<AppController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Welcome ${appController.currentUser.value!.name}", style: const TextStyle(fontSize: 20)),

              const SizedBox(height: 20),

              // 🔘 Button
              GestureDetector(
                // onTap: controller.isInsideOffice.value ? () => controller.checkIn() : null,
                child: Container(
                  height: 140,
                  width: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: controller.isInsideOffice.value
                        ? const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF2DD4BF)])
                        : null,
                    color: controller.isInsideOffice.value ? null : Colors.grey.shade400,
                  ),
                  child: const Center(
                    child: Text("CHECK-IN", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 📍 Status Text..
              Text(
                controller.isInsideOffice.value ? "You are inside office" : "You are outside office",
                style: TextStyle(color: controller.isInsideOffice.value ? Colors.green : Colors.red, fontSize: 16),
              ),
            ],
          );
        }),
      ),
    );
  }
}
