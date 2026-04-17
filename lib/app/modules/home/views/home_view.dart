// ignore_for_file: prefer_const_constructors, no_leading_underscores_for_local_identifiers

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/modules/Search/bindings/search_binding.dart';
import 'package:onlya_english/app/modules/Search/views/search_view.dart';
import 'package:onlya_english/app/modules/account/bindings/account_binding.dart';
import 'package:onlya_english/app/modules/account/views/account_view.dart';
import 'package:onlya_english/app/modules/classrooms/bindings/classroom_binding.dart';
import 'package:onlya_english/app/modules/classrooms/view/classroom_view.dart';
import 'package:onlya_english/app/modules/flashcard/bindings/flashcard_binding.dart';
import 'package:onlya_english/app/modules/flashcard/views/flashcard_preview_view.dart';
import 'package:onlya_english/app/modules/gamification/bindings/gamification_binding.dart';
import 'package:onlya_english/app/modules/gamification/views/leaderboard_view.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import '../controllers/home_controller.dart';
import '../../course/controllers/course_controller.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/modules/notifications/controllers/notification_controller.dart';
import '../../../themes/snackbar.dart';
import '../../../routes/bound_widget.dart';

/**
 * Giao diện chính của ứng dụng (HomeView).
 * Đóng vai trò là "vỏ" (Shell) chứa toàn bộ hệ thống điều hướng chính:
 * - Bottom Navigation Bar (Dạng nổi): Cho phép chuyển đổi giữa 5 Tab chính: Trang chủ, Khóa học, Thẻ từ, Xếp hạng, Cá nhân.
 * - Dashboard: Hiển thị thông tin tổng quan, tiến độ học tập và các lối tắt kỹ năng.
 * - Tích hợp các module khác quan qua [BoundWidget] để quản lý Binding riêng biệt.
 */
class HomeView extends StatelessWidget {
  final HomeController controller = Get.put(HomeController());
  HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Danh sách các màn hình tương ứng với từng Tab
    final List<Widget> _screens = [
      _buildDashboard(context), // Tab 0: Bảng điều khiển chính
      BoundWidget(
        binding: ClassroomBinding(),
        child: ClassroomView(),
      ), // Tab 1: Luyện tập/Khóa học
      BoundWidget(
        binding: FlashcardBinding(),
        child: FlashcardPreviewView(),
      ), // Tab 2: Quản lý Flashcard
      BoundWidget(
        binding: GamificationBinding(),
        child: LeaderboardView(),
      ), // Tab 3: Bảng xếp hạng
      BoundWidget(
        binding: AccountBinding(),
        child: AccountView(),
      ), // Tab 4: Hồ sơ cá nhân
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Hiển thị màn hình dựa trên index hiện tại
          Obx(() => IndexedStack(
                index: controller.currentIndex.value,
                children: _screens,
              )),
          
          // --- Thanh Điều Hướng Nổi (Floating Navigation Bar) ---
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: Container(
              height: 76,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.home_rounded, 'Trang chủ'),
                  _buildNavItem(1, Icons.auto_stories_rounded, 'Khóa học'),
                  _buildNavItem(2, Icons.style_rounded, 'Thẻ từ'),
                  _buildNavItem(3, Icons.emoji_events_rounded, 'Xếp hạng'),
                  _buildNavItem(4, Icons.person_rounded, 'Hồ sơ'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Bảng điều khiển chính (Dashboard).
   * Chứa lời chào, tiến độ học tập, các kỹ năng chính và gợi ý cá nhân hóa.
   */
  Widget _buildDashboard(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Phần Đầu Trang (Header) ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      final authController = Get.find<AuthController>();
                      return Row(
                        children: [
                          Text(
                            'Chào buổi sáng, ${controller.displayName.value.split(' ').first} 👋',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          // Biểu tượng hội viên VIP
                          if (authController.isVip.value)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.amber, width: 0.5),
                              ),
                              child: Text(
                                'PRO',
                                style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber[800]),
                              ),
                            ),
                        ],
                      );
                    }),
                    const SizedBox(height: 4),
                    Text(
                      'Tiếp tục hành trình học nào!',
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nút truy cập Admin Dashboard (Chỉ dành cho quản trị viên)
                  Obx(() {
                    final authController = Get.find<AuthController>();
                    if (authController.isAdmin.value) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_DASHBOARD),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.admin_panel_settings_rounded, color: Colors.redAccent, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  'Admin',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    color: Colors.redAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  // Nút Thông báo (Có hiển thị số lượng chưa đọc)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(() {
                        final authController = Get.find<AuthController>();
                        if (authController.isAdmin.value) return const SizedBox.shrink();

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            GestureDetector(
                              onTap: () => Get.toNamed(AppRoutes.NOTIFICATIONS),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.notifications_rounded, color: Colors.orange, size: 22),
                              ),
                            ),
                            Obx(() {
                              final notificationController = Get.find<NotificationController>();
                              final count = notificationController.unreadCount.value;
                              if (count == 0) return const SizedBox.shrink();
                              return Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                  child: Text(
                                    count > 9 ? '9+' : '$count',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              );
                            }),
                          ],
                        );
                      }),
                      const SizedBox(width: 12),
                      // Lối tắt nhanh vào Tab Hồ sơ
                      GestureDetector(
                        onTap: () => controller.currentIndex.value = 4,
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: AppTheme.primary.withOpacity(0.1),
                          child: Icon(Icons.person_rounded, color: AppTheme.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // --- Thẻ Tiến Độ (Streak Card) ---
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.PROGRESS),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, Color(0xFF6366F1)], 
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Chuỗi học tập vinh quang! 🔥',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nhấn để xem thống kê chi tiết & thành tích của bạn!',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // --- Các Kỹ Năng Chính (Main Skills) ---
          _buildSkillSection(
            title: 'Kỹ năng Nghe',
            subtitle: 'Luyện tập khả năng nghe hiểu thông qua các hội thoại',
            icon: Icons.headset_rounded,
            color: const Color(0xFF8B5CF6),
            onTap: () => Get.toNamed(AppRoutes.LISTENING),
          ),
          const SizedBox(height: 24),
          _buildSkillSection(
            title: 'Kỹ năng Đọc',
            subtitle: 'Cải thiện từ vựng và ngữ pháp qua các bài báo',
            icon: Icons.menu_book_rounded,
            color: const Color(0xFF10B981),
            onTap: () => Get.toNamed(AppRoutes.READING),
          ),
          const SizedBox(height: 24),
          _buildSkillSection(
            title: 'Kỹ năng Viết',
            subtitle: 'Rèn luyện kỹ năng viết câu và các bài luận ngắn',
            icon: Icons.edit_note_rounded,
            color: const Color(0xFFF59E0B),
            onTap: () => Get.toNamed(AppRoutes.ESSAY),
          ),
          const SizedBox(height: 32),

          // --- Gợi ý cá nhân hóa (Personalization Engine) ---
          Obx(() {
            if (controller.recommendedTopics.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Gợi ý dành riêng cho bạn 🎯'),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: controller.recommendedTopics.length,
                    itemBuilder: (context, index) {
                      final topic = controller.recommendedTopics[index];
                      return _buildCourseCard(
                        topic.topicName, 
                        const Color(0xFF6366F1),
                        topic.imageUrl,
                        () async {
                          final courseController = Get.find<CourseController>();
                          await courseController.getSpeakingTopicData(topic.topicId);
                          Get.toNamed(AppRoutes.SPEAKING_PRACTICE);
                        }
                      );
                    },
                  ),
                ),
                const SizedBox(height: 40),
              ],
            );
          }),

          // --- Lưới tính năng bổ trợ (Features Grid) ---
          _buildSectionHeader('Tính năng đặc biệt'),
          const SizedBox(height: 16),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 140, 
            ),
            children: [
              _buildSkillCard(Icons.smart_toy_rounded, 'AI Buddy', 'Hỏi đáp thông minh', Colors.purple, AppRoutes.AI_CHATBOT),
              _buildSkillCard(Icons.forum_rounded, 'Cộng đồng', 'Kết nối bạn học', AppTheme.success, AppRoutes.COMMUNITY),
              Obx(() {
                final authController = Get.find<AuthController>();
                return _buildSkillCard(
                  Icons.workspace_premium_rounded, 
                  authController.isVip.value ? 'Hội viên VIP' : 'Nâng cấp VIP', 
                  authController.isVip.value ? 'Đang kích hoạt' : 'Kích hoạt ngay', 
                  authController.isVip.value ? Colors.amber : Colors.redAccent, 
                  AppRoutes.CHECKOUT
                );
              }),
              _buildSkillCard(Icons.notifications_active_rounded, 'Thông báo', 'Tin tức & Bài học', Colors.orange, AppRoutes.NOTIFICATIONS),
            ],
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Tiêu đề các mục lớn trên trang chủ.
   */
  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        TextButton(
          onPressed: () {
            try {
              Get.find<NotificationController>().markAllAsRead();
            } catch (e) {
              debugPrint('NotificationController chưa được khởi tạo');
            }
          },
          child: Text('Tất cả', style: GoogleFonts.outfit(color: AppTheme.primary, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  /**
   * Thành phần: Thẻ hiển thị bài học/khóa học.
   */
  Widget _buildCourseCard(String title, Color color, String imageUrl, VoidCallback onTap) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isHovered = false;
        return MouseRegion(
          onEnter: (_) => setState(() => isHovered = true),
          onExit: (_) => setState(() => isHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 180,
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: isHovered ? color.withOpacity(0.15) : Colors.black.withOpacity(0.03),
                    blurRadius: isHovered ? 25 : 20,
                    offset: isHovered ? const Offset(0, 12) : const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: isHovered ? color.withOpacity(0.3) : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: color.withOpacity(0.1),
                              child: Icon(Icons.broken_image_rounded, color: color),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Progress bar mini
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: 0.4,
                            backgroundColor: color.withOpacity(0.1),
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                            minHeight: 4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '40%',
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }
    );
  }

  /**
   * Thành phần: Thẻ lớn cho từng kỹ năng chính (Nghe, Đọc, Viết).
   */
  Widget _buildSkillSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 10)),
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: color.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.outfit(
                          fontSize: 19, 
                          fontWeight: FontWeight.bold, 
                          color: AppTheme.textPrimary,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 14, 
                          color: AppTheme.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /**
   * Thành phần: Thẻ kỹ năng trong lưới (Grid).
   */
  Widget _buildSkillCard(IconData icon, String title, String subtitle, Color color, String route) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => Get.toNamed(route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.25), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.4), size: 16),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.outfit(fontSize: 10, color: AppTheme.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /**
   * Thành phần: Nút điều hướng trên Bottom Navigation Bar.
   */
  Widget _buildNavItem(int index, IconData icon, String label) {
    return Obx(() {
      bool isSelected = controller.currentIndex.value == index;
      return GestureDetector(
        onTap: () => controller.currentIndex.value = index,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary.withOpacity(0.6),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              isSelected ? '●' : '',
              style: TextStyle(color: AppTheme.primary, fontSize: 8),
            ),
          ],
        ),
      );
    });
  }
}
