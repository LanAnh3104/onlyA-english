// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/modules/account/controllers/account_controller.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

import 'louout_button.dart';
import 'change-pass-button.dart';

class ListManagement extends StatelessWidget {
  const ListManagement({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountController _controller = Get.find<AccountController>();

    return Obx(() {
      final user = _controller.userInfo.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Thông tin cá nhân'),
          _buildActionTile(
            onTap: () => Get.toNamed(AppRoutes.EDIT_INFOMATION),
            icon: Icons.edit_note_rounded,
            title: 'Cập nhật thông tin',
            subtitle: 'Chỉnh sửa tên, ngày sinh và giới tính',
            color: AppTheme.primary,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            icon: Icons.email_rounded,
            label: 'Địa chỉ Email',
            content: user?.email ?? "Chưa cung cấp",
            badge: 'Đã xác minh',
          ),
          _buildInfoCard(
            icon: Icons.cake_rounded,
            label: 'Ngày sinh',
            content: user?.dateOfBirth ?? "Chưa đặt",
          ),
          _buildInfoCard(
            icon: Icons.person_rounded,
            label: 'Giới tính',
            content: user?.sex ?? "Chưa đặt",
          ),
          
          const SizedBox(height: 32),
          _buildSectionTitle('Học tập & Phân tích'),
          _buildActionTile(
            onTap: () => Get.toNamed(AppRoutes.PROGRESS),
            icon: Icons.auto_graph_rounded,
            title: 'Tiến độ học tập',
            subtitle: 'Xem thống kê và thành tựu của bạn',
            color: const Color(0xFF6366F1),
          ),
          
          const SizedBox(height: 16),
          Obx(() {
            final authController = Get.find<AuthController>();
            if (authController.isAdmin.value) {
              return _buildActionTile(
                onTap: () => Get.toNamed(AppRoutes.ADMIN_DASHBOARD),
                icon: Icons.admin_panel_settings_rounded,
                title: 'Bảng quản trị',
                subtitle: 'Quản lý dữ liệu hệ thống',
                color: const Color(0xFFF59E0B), // Amber
              );
            }
            return const SizedBox.shrink();
          }),
          
          const SizedBox(height: 32),
          _buildSectionTitle('Cài đặt ứng dụng'),
          _buildThemeToggleTile(_controller),
          
          const SizedBox(height: 32),
          _buildSectionTitle('Bảo mật & Phiên đăng nhập'),
          const ChangePassButton(),
          const SizedBox(height: 12),
          const LogoutButton(),
          const SizedBox(height: 40),
        ],
      );
    });
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 16),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppTheme.textSecondary.withOpacity(0.6),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon, 
    required String label, 
    required String content,
    String? badge,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.outfit(
                        fontSize: 12, 
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4ADE80).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge,
                          style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFF166534), fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: GoogleFonts.outfit(
                    fontSize: 15, 
                    color: AppTheme.textPrimary, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeToggleTile(AccountController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.dark_mode_rounded, color: Color(0xFF6366F1), size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chế độ tối',
                  style: GoogleFonts.outfit(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'Giảm mỏi mắt và tiết kiệm pin',
                  style: GoogleFonts.outfit(
                    fontSize: 13, 
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Obx(() => Switch.adaptive(
            value: controller.isDarkMode.value,
            onChanged: (value) => controller.toggleDarkMode(value),
            activeColor: AppTheme.primary,
          )),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required VoidCallback onTap,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.08), color.withOpacity(0.02)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 16, 
                      fontWeight: FontWeight.bold, 
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.outfit(
                      fontSize: 13, 
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textSecondary.withOpacity(0.3), size: 16),
          ],
        ),
      ),
    );
  }
}
