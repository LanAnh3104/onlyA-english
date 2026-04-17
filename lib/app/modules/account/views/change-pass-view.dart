import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/account_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện Đổi mật khẩu (ChangePassView).
 * Thiết kế cao cấp theo phong cách Cosmic/Glassmorphism.
 */
class ChangePassView extends GetView<AccountController> {
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  ChangePassView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Security',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // 1. Phông nền Gradient chiều sâu
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A), // Slate 900
                  Color(0xFF1E1B4B), // Indigo 950
                ],
              ),
            ),
          ),
          
          // 2. Nội dung chính
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const _HeaderIcon(),
                  const SizedBox(height: 48),
                  
                  // Form nhập liệu
                  _buildLabel('Mật khẩu hiện tại'),
                  Obx(() => _buildGlassField(
                    controller: currentPasswordController,
                    hint: 'Nhập mật khẩu cũ',
                    icon: Icons.lock_person_rounded,
                    isObscure: controller.isCurrentPasswordVisible,
                    toggle: controller.toggleCurrentPasswordVisibility,
                    errorText: controller.currentPasswordError.value.isEmpty ? null : controller.currentPasswordError.value,
                  )),
                  const SizedBox(height: 24),

                  _buildLabel('Mật khẩu mới'),
                  Obx(() => _buildGlassField(
                    controller: newPasswordController,
                    hint: 'Ít nhất 6 ký tự',
                    icon: Icons.vpn_key_rounded,
                    isObscure: controller.isPasswordVisible,
                    toggle: controller.togglePasswordVisibility,
                    errorText: controller.newPasswordError.value.isEmpty ? null : controller.newPasswordError.value,
                  )),
                  const SizedBox(height: 24),

                  _buildLabel('Xác nhận mật khẩu mới'),
                  Obx(() => _buildGlassField(
                    controller: confirmPasswordController,
                    hint: 'Nhập lại mật khẩu mới',
                    icon: Icons.verified_user_rounded,
                    isObscure: controller.isConfirmPasswordVisible,
                    toggle: controller.toggleConfirmPasswordVisibility,
                    errorText: controller.confirmPasswordError.value.isEmpty ? null : controller.confirmPasswordError.value,
                  )),
                  
                  const SizedBox(height: 56),
                  
                  // Nút hành động
                  Obx(() => SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: controller.isLoading.value ? null : () {
                        controller.changePassword(
                          currentPasswordController.text,
                          newPasswordController.text,
                          confirmPasswordController.text,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 8,
                        shadowColor: AppTheme.primary.withValues(alpha: 0.5),
                      ),
                      child: controller.isLoading.value
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text('Cập nhật mật khẩu', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  )),
                  
                  const SizedBox(height: 24),
                  Text(
                    'Đảm bảo mật khẩu của bạn có ít nhất 6 ký tự để bảo mật nhất.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white70),
      ),
    );
  }

  Widget _buildGlassField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required RxBool isObscure,
    required VoidCallback toggle,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: TextField(
                controller: controller,
                obscureText: !isObscure.value,
                style: GoogleFonts.outfit(color: Colors.white),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: GoogleFonts.outfit(color: Colors.white38),
                  prefixIcon: Icon(icon, color: AppTheme.primary, size: 22),
                  suffixIcon: IconButton(
                    onPressed: toggle,
                    icon: Icon(
                      isObscure.value ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      color: Colors.white38,
                      size: 20,
                    ),
                  ),
                  filled: false,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              errorText,
              style: GoogleFonts.outfit(color: Colors.redAccent, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppTheme.primary, Color(0xFF6366F1)]),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: AppTheme.primary.withValues(alpha: 0.4), blurRadius: 20, spreadRadius: 2),
          ],
        ),
        child: const Icon(Icons.shield_rounded, color: Colors.white, size: 48),
      ),
    );
  }
}