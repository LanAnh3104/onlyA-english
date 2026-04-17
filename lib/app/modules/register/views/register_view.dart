import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../middleware/auth/controllers/auth_controller.dart';
import '../../../themes/theme.dart';
import '../../login/views/widgets/custom_text_field.dart';
import 'widgets/register_button.dart';

/**
 * Màn hình Đăng ký tài khoản (RegisterView).
 * Cung cấp giao diện để người dùng mới tạo tài khoản:
 * - Thu thập thông tin: Tên hiển thị, Email, Mật khẩu và Xác nhận mật khẩu.
 * - Sử dụng giao diện Glassmorphism đồng bộ với hệ thống xác thực.
 * - Tích hợp trực tiếp với [AuthController] để xử lý đăng ký qua Firebase.
 * - Hiển thị thông báo lỗi hoặc thành công theo thời gian thực.
 */
class RegisterView extends StatelessWidget {
  // Quản lý các ô nhập liệu
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController displayNameController = TextEditingController();

  RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController _auth = Get.find<AuthController>();
    
    return Scaffold(
      body: Stack(
        children: [
          // 1. Nền không gian (Hiệu ứng Mesh Gradient từ Theme)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  AppTheme.authGradientStart,
                  AppTheme.authGradientMid,
                  AppTheme.authGradientEnd,
                ],
              ),
            ),
          ),
          
          // 2. Hiệu ứng phát sáng trang trí
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          
          // 3. Nội dung chính của màn hình
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOutExpo,
                  tween: Tween(begin: 0.0, end: 1.0),
                  builder: (context, value, child) {
                    // Hoạt ảnh mờ dần và trượt lên khi vào màn hình
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 30 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Thanh tiêu đề với nút quay lại
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Get.back(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
                          ),
                          const Spacer(),
                          const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 32),
                          const SizedBox(width: 40),
                          const Spacer(),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      Text(
                        'Tham gia ngay! 🚀',
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: const [
                            Shadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 10)
                          ]
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Thẻ đăng ký Glassmorphism (Hiệu ứng kính mờ)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tạo tài khoản ✨',
                                  style: GoogleFonts.outfit(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Khởi đầu hành trình chinh phục tiếng Anh.',
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 32),

                                // Ô nhập Họ và tên
                                CustomTextField(
                                  controller: displayNameController,
                                  labelText: 'Họ và tên của bạn',
                                  prefixIcon: Icons.person_outline_rounded,
                                  suffixIcon_Password: false,
                                ),
                                
                                // Ô nhập Email
                                CustomTextField(
                                  controller: emailController,
                                  labelText: 'Địa chỉ Email',
                                  prefixIcon: Icons.alternate_email_rounded,
                                  suffixIcon_Password: false,
                                ),
                                
                                // Ô nhập Mật khẩu (với chức năng ẩn/hiện)
                                Obx(() {
                                  return CustomTextField(
                                    controller: passwordController,
                                    labelText: 'Mật khẩu',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    suffixIcon_Password: true,
                                    obscureText: !_auth.isPasswordVisible.value,
                                    toggleVisibility: _auth.togglePasswordVisibility,
                                    isPasswordVisible: _auth.isPasswordVisible,
                                  );
                                }),
                                
                                // Ô xác nhận Mật khẩu
                                Obx(() {
                                  return CustomTextField(
                                    controller: confirmPasswordController,
                                    labelText: 'Xác nhận mật khẩu',
                                    prefixIcon: Icons.verified_user_outlined,
                                    suffixIcon_Password: false,
                                    obscureText: !_auth.isPasswordVisible.value,
                                    toggleVisibility: _auth.togglePasswordVisibility,
                                    isPasswordVisible: _auth.isPasswordVisible,
                                  );
                                }),
                                
                                const SizedBox(height: 24),

                                // Hiển thị thông báo trạng thái/lỗi từ AuthController
                                Obx(() {
                                  final auth = Get.find<AuthController>();
                                  if (auth.statusMessage.value.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: auth.statusColor.value.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: auth.statusColor.value.withOpacity(0.4)),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(auth.statusIcon.value, color: auth.statusColor.value, size: 20),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            auth.statusMessage.value,
                                            style: GoogleFonts.outfit(
                                              fontSize: 13,
                                              color: auth.statusColor.value,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),

                                // Nút bấm thực hiện Đăng ký (đã tích hợp logic kiểm tra)
                                RegisterButton(
                                  emailController: emailController,
                                  passwordController: passwordController,
                                  confirmPasswordController: confirmPasswordController,
                                  displayNameController: displayNameController,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Liên kết quay lại trang Đăng nhập
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.outfit(color: Colors.white70, fontSize: 15),
                            children: [
                               const TextSpan(text: 'Đã có tài khoản? '),
                              TextSpan(
                                text: 'Đăng nhập',
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
