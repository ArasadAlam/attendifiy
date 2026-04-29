import 'package:attendify/modules/admin_dashboard/admin_dashboard_binding.dart';
import 'package:attendify/modules/admin_dashboard/admin_dashboard_view.dart';
import 'package:attendify/modules/employee_dashboard/employee_dashboard_binding.dart';
import 'package:attendify/modules/employee_dashboard/employee_dashboard_view.dart';
import 'package:get/get.dart';
import '../modules/admin_dashboard/employee_history_admin.dart';
import '../modules/auth/login_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/employee_dashboard/employee_history.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.login, page: () => LoginView(), binding: LoginBinding()),
    GetPage(
      name: AppRoutes.employeeDashboard,
      page: () => EmployeeDashboardView(),
      binding: EmployeeDashboardBinding(),
    ),
    GetPage(name: AppRoutes.adminDashboard, page: () => AdminDashboardView(), binding: AdminDashboardBinding()),
    GetPage(name: AppRoutes.employeeHistory, page: () => EmployeeHistory()),
    GetPage(name: AppRoutes.employeeHistoryAdmin, page: () => EmployeeHistoryAdmin()),


  ];
}
