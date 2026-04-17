import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../middleware/auth/controllers/auth_controller.dart';
import '../../../themes/snackbar.dart';
import '../../../themes/theme.dart';
import 'widgets/custom_text_field.dart';

/**
 * Màn hình Quên mật khẩu (ForgotPasswordView).
 * Cho phép người dùng yêu cầu gửi liên kết đặt lại mật khẩu qua email:
 * - Giao diện đồng bộ với màn hình Đăng nhập (Glassmorphism & Background).
 * - Kiểm tra tính hợp lệ của email trước khi gửi yêu cầu.
 * - Tương tác trực tiếp với [AuthController] để thực hiện gửi email qua Firebase.
 * - Tự động điều hướng về màn hình Đăng nhập sau khi gửi thành công.
 */
class ForgotPasswordView extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  
  // Trạng thái cục bộ cho UI
  final RxBool isLoading = false.obs;
  final RxString statusMessage = ''.obs;
  final Rx<Color> statusColor = Colors.transparent.obs;
  final Rx<IconData> statusIcon = Icons.info_outline.obs;

  ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        ),
      ),
      body: Stack(
        children: [
          // 1. Nền Gradient chuyển màu
          _buildBackground(),
          
          // 2. Nội dung chính
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildHeaderIcon(),
                  const SizedBox(height: 32),
                  _buildGlassmorphismCard(), // Thẻ nhập liệu chính
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Xây dựng nền Gradient và các hiệu ứng phát sáng.
   */
  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A), // Xanh đen sâu
            Color(0xFF1E1B4B), // Indigo tối
            Color(0xFF312E81), // Indigo vừa
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6366F1).withOpacity(0.15),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFC026D3).withOpacity(0.1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Biểu tượng ổ khóa ở đầu trang.
   */
  Widget _buildHeaderIcon() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: const Icon(Icons.lock_open_rounded, color: Colors.white, size: 64),
    );
  }

  /**
   * Thành phần: Thẻ Glassmorphism chứa form nhập Email.
   */
  Widget _buildGlassmorphismCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Quên mật khẩu?',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Nhập email đã đăng ký để nhận liên kết khôi phục.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: Colors.white60,
                ),
              ),
              const SizedBox(height: 32),
              
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Địa chỉ Email',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ),
              CustomTextField(
                controller: emailController,
                labelText: '',
                prefixIcon: Icons.alternate_email_rounded,
                suffixIcon_Password: false,
              ),
              
              // Hiển thị thông báo trạng thái
              Obx(() => _buildStatusMessage()),
              
              const SizedBox(height: 30),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  /**
   * Thành phần: Hiển thị thông báo lỗi hoặc thành công tích hợp trong form.
   */
  Widget _buildStatusMessage() {
    if (statusMessage.value.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: statusColor.value.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.value.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(statusIcon.value, color: statusColor.value, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              statusMessage.value,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: statusColor.value,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Nút bấm gửi yêu cầu khôi phục.
   */
  Widget _buildSubmitButton() {
    return Obx(() => isLoading.value
      ? const Center(child: CircularProgressIndicator(color: Colors.white))
      : ElevatedButton(
          onPressed: _handleSubmit,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            backgroundColor: const Color(0xFF6366F1), // Indigo
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: Text(
            'Gửi liên kết khôi phục',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
    );
  }

  /**
   * Phương thức hiển thị thông báo và tự động ẩn.
   */
  void _showMessage(String message, Color color, IconData icon) {
    statusMessage.value = message;
    statusColor.value = color;
    statusIcon.value = icon;
    
    // Tự động xóa thông báo sau 7 giây
    Future.delayed(const Duration(seconds: 7), () {
      if (statusMessage.value == message) {
        statusMessage.value = '';
      }
    });
  }

  /**
   * Xử lý hành động khi nhấn nút gửi.
   * - Kiểm tra đầu vào.
   * - Gọi API từ AuthController.
   * - Điều hướng người dùng sau khi hoàn tất.
   */
  Future<void> _handleSubmit() async {
    final AuthController authController = Get.find<AuthController>();
    String email = emailController.text.trim();
    
    // Kiểm tra tính hợp lệ của email
    if (email.isEmpty) {
      _showMessage('Vui lòng nhập địa chỉ email của bạn', AppTheme.warning, Icons.warning_amber_rounded);
      return;
    }

    if (!GetUtils.isEmail(email)) {
      _showMessage('Địa chỉ email không đúng định dạng', AppTheme.warning, Icons.warning_amber_rounded);
      return;
    }

    isLoading.value = true;
    statusMessage.value = ''; 

    try {
      bool success = await authController.sendPasswordResetEmail(email);
      
      if (success) {
        _showMessage('Đã gửi liên kết! Vui lòng kiểm tra hộp thư $email.', AppTheme.success, Icons.check_circle_outline_rounded);
        
        // Đợi 3 giây để người dùng đọc thông báo rồi quay về trang đăng nhập
        await Future.delayed(const Duration(milliseconds: 3000));
        Get.offAllNamed('/login');
      } else {
        _showMessage('Xảy ra lỗi khi gửi email. Hãy kiểm tra lại địa chỉ!', AppTheme.error, Icons.error_outline_rounded);
      }
    } catch (e) {
      _showMessage('Lỗi hệ thống: $e', AppTheme.error, Icons.error_outline_rounded);
    } finally {
      isLoading.value = false;
    }
  }
}

