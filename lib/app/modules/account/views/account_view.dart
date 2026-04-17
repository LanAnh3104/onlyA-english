import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/modules/account/views/widgets/infomation_widget.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/account_controller.dart';
import 'widgets/button_management.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';

/**
 * Giao diện màn hình Tài khoản (AccountView).
 * Hiển thị hồ sơ cá nhân, cấp độ, điểm số, và danh sách các tùy chọn cài đặt.
 */
class AccountView extends StatelessWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AccountController>();
    
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.primary,
        backgroundColor: AppTheme.surface,
        // Kéo để làm mới thông tin người dùng từ Firestore
        onRefresh: () async => controller.loadUserInfo(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // 1. Header (Thanh đầu trang) với hiệu ứng thu phóng
            _buildImmersiveHeader(),
            
            // 2. Thanh tiêu đề và nút Thông báo
            _buildTopBar(),

            // 3. Phần Menu cài đặt bên dưới (Bo góc tròn 40px)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 120),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, -10),
                    ),
                  ],
                ),
                child: const ListManagement(), // Widget chứa danh sách các nút cài đặt
              ),
            ),
          ],
        ),
      ),
    );
  }

  /**
   * Widget thành phần: Đầu trang (SliverAppBar) với hiệu ứng Gradient Teal.
   * Chứa InfomationWidget hiển thị Avatar và các thông số (XP, Streak, Lv).
   */
  Widget _buildImmersiveHeader() {
    return SliverAppBar(
      expandedHeight: 400,
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      stretch: true,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Ảnh nền với dải màu Teal (Xanh mòng két)
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F766E), // Teal 700
                    Color(0xFF0D9488), // Teal 600
                    Color(0xFF14B8A6), // Teal 500
                  ],
                ),
              ),
            ),
            // Vật thể trang trí hình tròn mờ
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            // Widget hiển thị Thông tin người dùng (Avatar, Tên, Cấp độ)
            const Center(
              child: InfomationWidget(),
            ),
          ],
        ),
      ),
    );
  }

  /**
   * Widget thành phần: Thanh điều hướng phía trên header.
   * Gồm tiêu đề "Hồ sơ của tôi" và nút chuông thông báo.
   */
  Widget _buildTopBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Hồ sơ của tôi',
              style: GoogleFonts.outfit(
                fontSize: 28,
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
              ),
            ),
            Obx(() {
              final authController = Get.find<AuthController>();
              // Nếu là Admin thì có thể ẩn nút thông báo (tùy chỉnh logic)
              if (authController.isAdmin.value) return const SizedBox.shrink();
              
              return IconButton(
                onPressed: () => Get.toNamed(AppRoutes.NOTIFICATIONS),
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 20),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
