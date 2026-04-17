// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../modules/home/views/home_view.dart';
import '../../../modules/login/views/login_view.dart';
import '../controllers/auth_controller.dart';

class AuthCheckerView extends StatelessWidget {
  final AuthController _authController = Get.find<AuthController>();

  AuthCheckerView({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _authController.getLoggedIUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasData && snapshot.data != null) {
          // Người dùng đã đăng nhập, kiểm tra xem có phải admin không
          return Obx(() {
            if (_authController.isAdmin.value) {
              // Chuyển hướng sang trang Admin Dashboard
              Future.microtask(() => Get.offAllNamed(AppRoutes.ADMIN_DASHBOARD));
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return HomeView();
          });
        } else {
          return LoginView(); // Người dùng chưa đăng nhập
        }
      },
    );
  }
}
