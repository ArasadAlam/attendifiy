import 'package:get/get.dart';

import 'employee_dashboard_controller.dart';

class EmployeeDashboardBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<LoginController>(() => LoginController());
    Get.put<EmployeeDashboardController>(EmployeeDashboardController());
  }
}
