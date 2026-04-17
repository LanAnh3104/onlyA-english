import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';

/**
 * Giao diện Bảng điều khiển Quản trị (AdminDashboardView).
 * Đây là trung tâm quản lý toàn bộ ứng dụng dành cho Admin.
 * Bao gồm các số liệu thống kê, biểu đồ tăng trưởng và các menu quản lý từng phần hành cụ thể.
 */
class AdminDashboardView extends GetView<AdminController> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Màu nền xám nhạt hiện đại
      body: Stack(
        children: [
          // 1. Hình nền phần đầu trang (Header) với hiệu ứng Gradient tối
          _buildHeaderBackground(),
          
          // 2. Nội dung chính có thể cuộn
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Thanh tiêu đề phía trên (AppBar với tên và các nút chức năng)
                _buildSliverAppBar(),
                
                // 3. Các thẻ hiển thị thông số tổng quát (Người dùng, Bài học)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Obx(() => Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            label: 'Total Users',
                            value: '${controller.totalUsers.value}',
                            icon: Icons.people_outline_rounded,
                            color: const Color(0xFF6366F1),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            label: 'Lessons',
                            value: '${controller.totalLessons.value}',
                            icon: Icons.auto_stories_rounded,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    )),
                  ),
                ),

                // 4. Mục hiển thị Biểu đồ/Phân tích tăng trưởng
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildAnalyticsSection(),
                  ),
                ),

                // 5. Danh sách các Menu Quản lý chi tiết
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader('BẢNG ĐIỀU KHIỂN'),
                        const SizedBox(height: 16),
                        // Nút Menu: Quản lý Người dùng
                        _buildMenuTile(
                          title: 'Kiểm soát Truy cập',
                          subtitle: 'Quản lý vai trò và quyền hạn',
                          icon: Icons.admin_panel_settings_rounded,
                          color: const Color(0xFF6366F1),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_USER_MANAGE),
                        ),
                        // Nút Menu: Quản lý Flashcards
                        _buildMenuTile(
                          title: 'Cơ sở dữ liệu Từ vựng',
                          subtitle: 'Quản lý bộ sưu tập Flashcards',
                          icon: Icons.style_rounded,
                          color: const Color(0xFF8B5CF6),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_FLASHCARD_MANAGE),
                        ),
                        // Nút Menu: Quản lý Luyện nghe
                        _buildMenuTile(
                          title: 'Phòng Lab Nghe',
                          subtitle: 'Quản lý âm thanh và bản dịch',
                          icon: Icons.headphones_rounded,
                          color: const Color(0xFFEC4899),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_LISTENING_MANAGE),
                        ),
                        // Nút Menu: Quản lý Luyện đọc
                        _buildMenuTile(
                          title: 'Thư viện Bài đọc',
                          subtitle: 'Quản lý bài báo và câu hỏi',
                          icon: Icons.import_contacts_rounded,
                          color: const Color(0xFFF59E0B),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_READING_MANAGE),
                        ),
                        // Nút Menu: Quản lý Luyện nói
                        _buildMenuTile(
                          title: 'Phòng Luyện nói',
                          subtitle: 'Quản lý chủ đề luyện phát âm',
                          icon: Icons.record_voice_over_rounded,
                          color: const Color(0xFF10B981),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_SPEAKING_MANAGE),
                        ),
                        // Nút Menu: Quản lý Viết luận
                        _buildMenuTile(
                          title: 'Trung tâm Bài viết',
                          subtitle: 'Theo dõi và phản hồi bài viết',
                          icon: Icons.edit_note_rounded,
                          color: const Color(0xFF0EA5E9),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_ESSAY_MANAGE),
                        ),
                        // Nút Menu: Quản lý Cộng đồng
                        _buildMenuTile(
                          title: 'Điều phối Cộng đồng',
                          subtitle: 'Quản lý bài viết diễn đàn',
                          icon: Icons.forum_rounded,
                          color: const Color(0xFF6366F1),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_COMMUNITY_MANAGE),
                        ),
                        // Nút Menu: Gửi Thông báo hệ thống
                        _buildMenuTile(
                          title: 'Thông báo Hệ thống',
                          subtitle: 'Gửi thông báo cho người dùng',
                          icon: Icons.add_alert_rounded,
                          color: const Color(0xFFF59E0B),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_NOTIFICATION_MANAGE),
                        ),
                        // Nút Menu: Quản lý Hội viên VIP
                        _buildMenuTile(
                          title: 'Quản lý Hội viên VIP',
                          subtitle: 'Danh sách và quyền hạn Premium',
                          icon: Icons.workspace_premium_rounded,
                          color: Colors.amber,
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_VIP_MANAGE),
                        ),
                        // Nút Menu: Cấu hình hệ thống AI
                        _buildMenuTile(
                          title: 'Cấu hình AI',
                          subtitle: 'Tùy chỉnh hành vi của trợ lý',
                          icon: Icons.smart_toy_rounded,
                          color: const Color(0xFF10B981),
                          onTap: () => Get.toNamed(AppRoutes.ADMIN_AI_SETTINGS),
                        ),
                        
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Phần nền tối phía trên cùng ( Slate 900 -> Indigo 950 ).
   */
  Widget _buildHeaderBackground() {
    return Container(
      height: 300,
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
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 120,
              backgroundColor: const Color(0xFF6366F1).withOpacity(0.05),
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Thanh tiêu đề quản trị với Tiêu đề và các nút chức năng.
   */
  Widget _buildSliverAppBar() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      sliver: SliverToBoxAdapter(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bảng Quản Trị',
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Hệ thống trực tuyến',
                          style: GoogleFonts.outfit(fontSize: 14, color: Colors.white60),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _buildNotificationBell(), // Nút chuông thông báo giao dịch
                const SizedBox(width: 12),
                _buildTopIconButton(Icons.home_rounded, Colors.white24, () => Get.offAllNamed(AppRoutes.HOME)),
                const SizedBox(width: 12),
                _buildTopIconButton(Icons.logout_rounded, const Color(0xFFEF4444).withOpacity(0.2), () => _showLogoutConfirmation()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /**
   * Widget thành phần: Chuông thông báo có hiển thị số lượng thông báo chưa đọc.
   */
  Widget _buildNotificationBell() {
    return Obx(() {
      final unreadCount = controller.adminNotifications.where((n) => n['isRead'] == false).length;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          _buildTopIconButton(
            Icons.notifications_none_rounded, 
            Colors.white24, 
            () => _showNotificationsPopup()
          ),
          if (unreadCount > 0)
            Positioned(
              top: -5,
              right: -5,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                child: Text(
                  '$unreadCount',
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      );
    });
  }

  /**
   * Hiển thị danh sách thông báo giao dịch trong BottomSheet.
   */
  void _showNotificationsPopup() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Thông báo Giao dịch', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    for (var n in controller.adminNotifications) {
                      if (n['isRead'] == false) controller.markNotificationAsRead(n['id']);
                    }
                  },
                  child: Text('Đọc tất cả', style: GoogleFonts.outfit(color: AppTheme.primary)),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 12),
            Obx(() => controller.adminNotifications.isEmpty 
              ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('Không có thông báo mới', style: TextStyle(color: Colors.grey[400]))))
              : Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: controller.adminNotifications.length,
                    itemBuilder: (context, index) {
                      final notif = controller.adminNotifications[index];
                      final bool isRead = notif['isRead'] ?? false;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isRead ? Colors.transparent : Colors.blue.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          onTap: () {
                            if (!isRead) controller.markNotificationAsRead(notif['id']);
                          },
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.withOpacity(0.1),
                            child: const Icon(Icons.shopping_cart_rounded, color: Colors.green, size: 20),
                          ),
                          title: Text(notif['title'] ?? 'Giao dịch', style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold)),
                          subtitle: Text(notif['body'] ?? '', style: const TextStyle(fontSize: 12)),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (!isRead) Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle)),
                              const SizedBox(height: 4),
                              const Icon(Icons.chevron_right_rounded, size: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /**
   * Hàm trợ giúp: Xây dựng nút biểu tượng trên thanh AppBar.
   */
  Widget _buildTopIconButton(IconData icon, Color bg, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  /**
   * Hàm trợ giúp: Xây dựng thẻ hiển thị chỉ số (Stat Card).
   */
  Widget _buildStatCard({required String label, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 20),
          Text(
            value,
            style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Khu vực hiển thị biểu đồ phân tích.
   */
  Widget _buildAnalyticsSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tăng trưởng tuần',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text('+12.5%', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF059669))),
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 160,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildChartBar('T2', 0.4),
                _buildChartBar('T3', 0.6),
                _buildChartBar('T4', 0.5),
                _buildChartBar('T5', 0.8),
                _buildChartBar('T6', 0.9),
                _buildChartBar('T7', 0.7),
                _buildChartBar('CN', 1.0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Hàm trợ giúp: Xây dựng một cột trong biểu đồ.
   */
  Widget _buildChartBar(String label, double factor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: FractionallySizedBox(
            heightFactor: factor,
            child: Container(
              width: 16,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [const Color(0xFF6366F1), const Color(0xFF6366F1).withOpacity(0.3)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF94A3B8))),
      ],
    );
  }

  /**
   * Hàm trợ giúp: Xây dựng tiêu đề phân mục.
   */
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 1.5),
    );
  }

  /**
   * Hàm trợ giúp: Xây dựng một ô Menu bấm (ListTile).
   */
  Widget _buildMenuTile({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text(subtitle, style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B))),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFFCBD5E1)),
      ),
    );
  }

  Widget _buildActionTile({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                  Text(subtitle, style: GoogleFonts.outfit(fontSize: 13, color: color.withOpacity(0.7))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  /**
   * Hiển thị hộp thoại xác nhận đăng xuất.
   */
  void _showLogoutConfirmation() {
    Get.dialog(
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.logout_rounded, size: 64, color: Color(0xFFEF4444)),
                const SizedBox(height: 24),
                Text('Đăng xuất?', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(onPressed: () => Get.back(), child: Text('Hủy', style: GoogleFonts.outfit(color: Colors.grey))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                        onPressed: () { Get.back(); Get.find<AuthController>().logout(); },
                        child: Text('Đăng xuất', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
