// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, use_super_parameters

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/themes/theme.dart';

import '../../../../themes/snackbar.dart';

class LoginButton extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const LoginButton({
    Key? key,
    required this.emailController,
    required this.passwordController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () async {
          String email = emailController.text.trim();
          String password = passwordController.text;

          if (email.isEmpty || password.isEmpty) {
            authController.setStatus(
              'Thông tin không được để trống!',
              const Color(0xFFF59E0B),
              Icons.warning_amber_rounded,
            );
            return;
          }

          Get.dialog(
            Center(child: CircularProgressIndicator(color: AppTheme.primary)),
            barrierDismissible: false,
          );

          String? loginError = await authController.login(email, password);
          
          // Đảm bảo dialog đã đóng hoàn toàn bằng cách sử dụng Navigator trực tiếp
          // Tránh Get.back() vì nó có thể xung đột với snackbar controller của GetX
          if (Get.isDialogOpen ?? false) {
            Navigator.of(context).pop();
            // Đợi một chút để navigator transition hoàn tất hoàn toàn
            await Future.delayed(const Duration(milliseconds: 300));
          }

          if (loginError == null) {
            // Đăng nhập thành công, kiểm tra vai trò để chuyển hướng
            if (authController.isAdmin.value) {
              Get.offAllNamed(AppRoutes.ADMIN_DASHBOARD);
            } else {
              Get.offAllNamed(AppRoutes.HOME);
            }
          }
          // Nếu có lỗi, authController.setStatus() đã được gọi từ login()
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: AppTheme.primary.withOpacity(0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(
          'ĐĂNG NHẬP',
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
