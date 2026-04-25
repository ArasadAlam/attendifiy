import 'package:attendify/modules/admin_dashboard/admin_dashboard_controller.dart';
import 'package:get/get.dart';

class AdminDashboardBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<LoginController>(() => LoginController());
    Get.put<AdminDashboardController>(AdminDashboardController());
  }
}
