import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/modules/login/controllers/login_controller.dart';
import '../../../themes/theme.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/login_button.dart';

/**
 * Màn hình Đăng nhập (LoginView).
 * Cung cấp giao diện người dùng để truy cập vào hệ thống:
 * - Giao diện hiện đại với hiệu ứng Glassmorphism và Mesh Gradient.
 * - Hỗ trợ đăng nhập qua Email/Mật khẩu truyền thống.
 * - Tích hợp đăng nhập nhanh qua tài khoản Google.
 * - Hiển thị thông báo trạng thái trực tiếp (Lỗi/Thành công) từ AuthController.
 * - Hoạt ảnh xuất hiện mượt mà (Fade-in & Slide-up).
 */
class LoginView extends StatelessWidget {
  // Khởi tạo các controller cần thiết
  final LoginController controller = Get.put(LoginController());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginView({super.key});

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
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.authGradientStart,
                  AppTheme.authGradientMid,
                  AppTheme.authGradientEnd,
                ],
              ),
            ),
          ),
          
          // 2. Các vòng tròn trang trí (Glow effects)
          Positioned(
            top: -100,
            right: -100,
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
                    // Hiệu ứng hoạt ảnh khi vào màn hình (Mờ dần và trượt lên)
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
                      // Logo và tên ứng dụng
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 80,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'OnlyA English',
                        style: GoogleFonts.outfit(
                          fontSize: 36,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                          shadows: const [
                            Shadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 10)
                          ]
                        ),
                      ),
                      const SizedBox(height: 40),
                      
                      // Thẻ đăng nhập Glassmorphism (Hiệu ứng kính mờ)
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
                                  'Chào mừng trở lại! 👋',
                                  style: GoogleFonts.outfit(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Đăng nhập để tiếp tục hành trình của bạn.',
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                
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
                                
                                // Nút quên mật khẩu
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () => Get.toNamed('/forgot-password'),
                                    child: Text(
                                      'Quên mật khẩu?',
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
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
                                
                                // Nút bấm Đăng nhập tài khoản
                                LoginButton(
                                  emailController: emailController,
                                  passwordController: passwordController,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Phần đăng nhập mạng xã hội và chuyển hướng đăng ký
                      Column(
                        children: [
                          Row(
                            children: [
                              const Expanded(child: Divider(color: Colors.white30)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'Hoặc tiếp tục với',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider(color: Colors.white30)),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Nút đăng nhập bằng Google
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: controller.signInWithGoogle,
                              icon: const Icon(
                                Icons.g_mobiledata,
                                color: Color(0xFF4285F4), // Màu thương hiệu Google
                                size: 32,
                              ),
                              label: Text(
                                'Đăng nhập bằng Google',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 40),
                          
                          // Liên kết chuyển sang trang đăng ký tài khoản mới
                          GestureDetector(
                            onTap: () => Get.toNamed('/register'),
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 15),
                                children: [
                                  const TextSpan(text: 'Chưa có tài khoản? '),
                                  TextSpan(
                                    text: 'Đăng ký ngay',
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
                        ],
                      ),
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
