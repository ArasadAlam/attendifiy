import 'package:attendify/modules/employee_dashboard/employee_dashboard_binding.dart';
import 'package:attendify/modules/employee_dashboard/employee_dashboard_view.dart';
import 'package:get/get.dart';
import '../modules/auth/login_binding.dart';
import '../modules/auth/login_view.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.login, page: () => LoginView(), binding: LoginBinding()),
    GetPage(
      name: AppRoutes.employeeDashboard,
      page: () => EmployeeDashboardView(),
      binding: EmployeeDashboardBinding(),
    ),
  ];
}
