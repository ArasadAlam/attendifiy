import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import 'login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 9,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(child: Image.asset("assets/images/app_logo.png")),
                    Text(
                      textAlign: TextAlign.center,
                      "Smart attendance made simple and accurate",
                      style: TextStyle(color: Colors.black87, fontSize: 15),
                    ),
                    SizedBox(height: 35),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 10,
              child: Container(
                padding: EdgeInsets.only(left: 24, right: 24, top: 30),
                decoration: BoxDecoration(
                  color: AppColors.secondary, // Background color
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(50), topRight: Radius.circular(50)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Welcome 👋",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 25),

                      TextField(
                        maxLength: 48,
                        style: TextStyle(color: Colors.white, fontSize: 18),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        controller: controller.emailController,
                        decoration: InputDecoration(
                          labelText: "Email",
                          counterText: "",
                          labelStyle: TextStyle(color: Colors.white, fontSize: 18),
                          floatingLabelStyle: TextStyle(color: Colors.white, fontSize: 18),

                          // 👇 add icon here
                          prefixIcon: Icon(Icons.email, color: Colors.white, size: 20),
                          prefixIconConstraints: BoxConstraints(minWidth: 30, minHeight: 30),

                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),

                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 2)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Obx(
                        () => TextField(
                          maxLength: 16,
                          style: TextStyle(color: Colors.white, fontSize: 18),
                          controller: controller.passwordController,
                          obscureText: controller.isPasswordHidden.value,
                          decoration: InputDecoration(
                            labelText: "Password",
                            counterText: "",
                            labelStyle: TextStyle(color: Colors.white, fontSize: 18),
                            floatingLabelStyle: TextStyle(color: Colors.white, fontSize: 18),

                            // 👇 add icon here
                            prefixIcon: Icon(Icons.password, color: Colors.white, size: 20),
                            prefixIconConstraints: BoxConstraints(minWidth: 30, minHeight: 30),

                            // 👇 remove background
                            filled: false,
                            // 👇 reduce height
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                            // 👇 underline style
                            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 2)),
                            suffixIcon: IconButton(
                              icon: Icon(
                                controller.isPasswordHidden.value ? Icons.visibility_off : Icons.visibility,
                                color: Colors.white,
                                size: 20,
                              ),
                              onPressed: () {
                                controller.isPasswordHidden.toggle();
                              },
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 3),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: Text("Forgot Password?", style: TextStyle(color: Colors.white, fontSize: 15)),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Obx(
                        () => ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, 50),
                            backgroundColor: Colors.white,
                          ),
                          onPressed: controller.isLoading.value ? null : controller.login,
                          child: controller.isLoading.value
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text(
                                  "LOGIN",
                                  style: TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
