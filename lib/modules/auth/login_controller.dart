import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../controllers/app_controller.dart';
import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  var isPasswordHidden = true.obs;

  final AuthService _authService = Get.find();
  final UserService _userService = Get.find();
  final AppController _appController = Get.find();

  void login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Please enter email and password");
      return;
    } else if (!GetUtils.isEmail(email)) {
      Get.snackbar("Error", "Please enter a valid email");
      return;
    }

    isLoading.value = true;

    // 🔥 Step 1: Firebase Login
    final firebaseUser = await _authService.login(email, password);

    if (firebaseUser == null) {
      isLoading.value = false;
      return;
    }

    // 🔥 Step 2: Fetch Firestore user
    final user = await _userService.getUser(firebaseUser.uid);

    isLoading.value = false;

    if (user == null) {
      Get.snackbar("Error", "User not found. Contact admin.");
      return;
    }

    // Print user details..
    if (kDebugMode) {
      print("User Data >>>>>>>>>>>>>>>>>> $user");
    }

    // 🔥 Step 3: Save globally
    _appController.currentUser.value = user;

    // 🚀 Step 4: Navigate based on role
    if (user.role == 'admin') {
      // Navigate to Admin Dashboard
      Get.toNamed(AppRoutes.adminDashboard);
    } else if (user.role == 'employee') {
      // Navigate to Employee Dashboard
      Get.toNamed(AppRoutes.employeeDashboard);
    } else {
      // Unknown role
      Get.snackbar("Error", "Unknown user role. Contact admin.");
      return;
    }
  }
}
