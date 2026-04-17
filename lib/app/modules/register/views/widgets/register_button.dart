// ignore_for_file: prefer_const_constructors, use_super_parameters

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../../../../themes/snackbar.dart';

/**
 * Nút bấm Đăng ký tài khoản (RegisterButton).
 * Chứa logic kiểm tra tính hợp lệ của dữ liệu đầu vào và thực hiện yêu cầu đăng ký:
 * - Kiểm tra các trường thông tin bắt buộc.
 * - Kiểm tra mật khẩu khớp và độ mạnh của mật khẩu (Chữ hoa, chữ thường, số, độ dài).
 * - Hiển thị trạng thái chờ (Loading) khi đang thực hiện đăng ký với Firebase.
 * - Điều hướng người dùng về trang chủ sau khi đăng ký thành công.
 */
class RegisterButton extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController displayNameController;

  const RegisterButton({
    Key? key,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.displayNameController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    // Sử dụng Obx để theo dõi trạng thái isRegistering từ AuthController
    return Obx(() {
      final bool isBusy = authController.isRegistering.value;
      
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: isBusy ? null : () async {
            String email = emailController.text.trim();
            String password = passwordController.text.trim();
            String confirmPassword = confirmPasswordController.text.trim();
            String displayName = displayNameController.text.trim();

            // 1. Kiểm tra các trường rỗng
            if (email.isEmpty ||
                password.isEmpty ||
                confirmPassword.isEmpty ||
                displayName.isEmpty) {
              authController.setStatus(
                'Bạn phải điền đầy đủ tất cả các trường thông tin!',
                const Color(0xFFF59E0B), // Cảnh báo (Amber)
                Icons.warning_amber_rounded,
              );
              return;
            }

            // 2. Kiểm tra mật khẩu trùng khớp
            if (password != confirmPassword) {
              authController.setStatus(
                'Mật khẩu xác nhận không khớp. Vui lòng kiểm tra lại.',
                const Color(0xFFF59E0B),
                Icons.warning_amber_rounded,
              );
              return;
            }

            // 3. Kiểm tra độ mạnh của mật khẩu
            if (password.length < 6) {
              authController.setStatus(
                'Mật khẩu tối thiểu phải có 6 ký tự.',
                const Color(0xFFF59E0B),
                Icons.warning_amber_rounded,
              );
              return;
            }
            if (!password.contains(RegExp(r'[a-z]'))) {
              authController.setStatus(
                'Mật khẩu cần ít nhất một chữ cái viết thường.',
                const Color(0xFFF59E0B),
                Icons.warning_amber_rounded,
              );
              return;
            }
            if (!password.contains(RegExp(r'[A-Z]'))) {
              authController.setStatus(
                'Mật khẩu cần ít nhất một chữ cái viết hoa.',
                const Color(0xFFF59E0B),
                Icons.warning_amber_rounded,
              );
              return;
            }
            if (!password.contains(RegExp(r'[0-9]'))) {
              authController.setStatus(
                'Mật khẩu cần ít nhất một chữ số.',
                const Color(0xFFF59E0B),
                Icons.warning_amber_rounded,
              );
              return;
            }

            // Hiển thị vòng quay loading trong dialog
            Get.dialog(
              Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              barrierDismissible: false,
            );

            // Gọi phương thức đăng ký từ AuthController
            bool success = await authController.register(email, password, displayName);
            
            // Đóng dialog loading
            if (Get.isDialogOpen ?? false) {
              Navigator.of(context).pop();
              await Future.delayed(const Duration(milliseconds: 300));
            }

            if (success) {
              // Thông báo thành công và chuyển trang
              authController.setStatus(
                'Tạo tài khoản thành công! Chào mừng bạn.',
                const Color(0xFF22C55E), // Thành công (Green)
                Icons.check_circle_outline_rounded,
              );
              await Future.delayed(const Duration(milliseconds: 800));
              Get.offAllNamed('/home');
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isBusy ? Colors.grey : AppTheme.primary,
            foregroundColor: Colors.white,
            elevation: isBusy ? 0 : 8,
            shadowColor: AppTheme.primary.withOpacity(0.4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: isBusy 
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(
                'ĐĂNG KÝ TÀI KHOẢN',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
        ),
      );
    });
  }
}
