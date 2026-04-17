import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/gamification_controller.dart';
import 'package:onlya_english/app/themes/theme.dart';

/**
 * Giao diện Thành tựu (AchievementsView).
 * Hiển thị danh sách các huy hiệu/danh hiệu mà người dùng có thể đạt được.
 * Các huy hiệu được hiển thị dưới dạng lưới (Grid):
 * - Huy hiệu đã mở khóa: Hiển thị màu sắc rực rỡ và hiệu ứng đổ bóng.
 * - Huy hiệu chưa mở khóa: Hiển thị màu xám mờ và biểu tượng khóa.
 */
class AchievementsView extends GetView<GamificationController> {
  const AchievementsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Danh sách các loại huy hiệu và điều kiện đạt được
    final List<Map<String, dynamic>> badges = [
      {'id': 'beginner', 'title': 'Người mới', 'desc': 'Đạt 100 XP đầu tiên', 'icon': Icons.stars_rounded, 'color': Colors.orange},
      {'id': 'persistent', 'title': 'Kiên trì', 'desc': 'Tích lũy đủ 1000 XP', 'icon': Icons.bolt_rounded, 'color': Colors.yellow},
      {'id': 'flashcard_master', 'title': 'Bậc thầy Thẻ', 'desc': 'Hoàn thành 50 bộ Flashcard', 'icon': Icons.style_rounded, 'color': Colors.purple},
      {'id': 'listening_pro', 'title': 'Tai thính', 'desc': 'Hoàn thành 20 bài nghe', 'icon': Icons.headphones_rounded, 'color': Colors.green},
      {'id': 'reading_expert', 'title': 'Siêu đọc giả', 'desc': 'Đạt điểm tối đa 10 bài đọc', 'icon': Icons.book_rounded, 'color': Colors.blue},
      {'id': 'streak_7', 'title': 'Tuần lễ Vàng', 'desc': 'Học liên tiếp trong 7 ngày', 'icon': Icons.calendar_today_rounded, 'color': Colors.red},
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(), // Phần đầu trang (Nút quay lại, Tiêu đề)
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 40),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,         // 2 cột
                  crossAxisSpacing: 16,      // Khoảng cách ngang
                  mainAxisSpacing: 16,       // Khoảng cách dọc
                  childAspectRatio: 0.85,    // Tỉ lệ khung hình của thẻ
                ),
                itemCount: badges.length,
                itemBuilder: (context, index) {
                  final badge = badges[index];
                  return Obx(() {
                    // Kiểm tra trạng thái mở khóa từ controller
                    bool isUnlocked = controller.unlockedBadges.contains(badge['id']);
                    return _buildBadgeCard(badge, isUnlocked);
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /**
   * Thành phần: Tiêu đề trang Achievements.
   */
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 24, 20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thành tựu',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Theo dõi sự tiến bộ của bạn',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Thẻ hiển thị một huy hiệu cụ thể.
   * Cấu hình UI thay đổi linh hoạt dựa trên trạng thái [isUnlocked].
   */
  Widget _buildBadgeCard(Map<String, dynamic> badge, bool isUnlocked) {
    final Color badgeColor = badge['color'] as Color;
    
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isUnlocked ? badgeColor.withOpacity(0.3) : Colors.white.withOpacity(0.05),
          width: 1.5,
        ),
        boxShadow: isUnlocked ? [
          BoxShadow(
            color: badgeColor.withOpacity(0.1),
            blurRadius: 15,
            spreadRadius: 2,
          )
        ] : [],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Phần biểu tượng (Icon)
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnlocked ? badgeColor.withOpacity(0.1) : Colors.white.withOpacity(0.02),
                ),
              ),
              Icon(
                badge['icon'],
                size: 40,
                color: isUnlocked ? badgeColor : AppTheme.textSecondary.withOpacity(0.3),
              ),
              // Hiển thị ổ khóa nếu chưa đạt được
              if (!isUnlocked)
                Positioned(
                  right: 0, bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: AppTheme.surface, shape: BoxShape.circle),
                    child: Icon(Icons.lock_rounded, size: 14, color: AppTheme.textSecondary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Tên thành tựu
          Text(
            badge['title'],
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isUnlocked ? Colors.white : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          // Mô tả cách đạt được
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              badge['desc'],
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 11, 
                color: isUnlocked ? AppTheme.textSecondary : AppTheme.textSecondary.withOpacity(0.5)
              ),
            ),
          ),
        ],
      ),
    );
  }
}
