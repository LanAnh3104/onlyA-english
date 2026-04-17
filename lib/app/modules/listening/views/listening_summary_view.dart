// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/listening_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Màn hình tổng kết kết quả luyện nghe (ListeningSummaryView).
 * Hiển thị điểm số và thành tích sau khi hoàn thành bài học:
 * - Chúc mừng người dùng với biểu tượng thành tích.
 * - Thống kê số câu trả lời đúng trên tổng số câu hỏi.
 * - Cung cấp tùy chọn quay về trang chủ hoặc học lại bài vừa hoàn thành.
 */
class ListeningSummaryView extends GetView<ListeningController> {
  const ListeningSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Biểu tượng thành công (Badge)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.stars_rounded, size: 100, color: AppTheme.success),
                ),
                const SizedBox(height: 32),
                
                Text(
                  'Tuyệt vời! 🎉',
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Bạn đã hoàn thành bài luyện nghe này với kết quả rất ấn tượng.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 48),
                
                // Thẻ hiển thị chi tiết điểm số (Score summary Card)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    border: Border.all(color: AppTheme.border.withOpacity(0.5)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat('Câu đúng', '${controller.listeningScore.value}', AppTheme.success),
                          Container(width: 1, height: 40, color: AppTheme.border),
                          _buildStat('Tổng câu', '5', AppTheme.primary), 
                        ],
                      ),
                      const Divider(height: 48),
                      // Hiển thị tên bài học vừa học xong
                      Row(
                        children: [
                          Icon(Icons.auto_stories_rounded, size: 20, color: AppTheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              controller.selectedLesson.value?['title'] ?? 'Bài học Listening',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 64),
                
                // Các nút điều hướng điều khiển (Control buttons)
                ElevatedButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.HOME),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                    shadowColor: AppTheme.primary.withOpacity(0.4),
                  ),
                  child: Text(
                    'VỀ TRANG CHỦ',
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    // Đặt lại trạng thái để học lại từ đầu
                    controller.currentSectionIndex.value = 0;
                    controller.listeningScore.value = 0;
                    Get.offNamed(AppRoutes.LISTENING_PREVIEW);
                  },
                  child: Text(
                    'Học lại bài này',
                    style: GoogleFonts.outfit(
                      color: AppTheme.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /**
   * Widget hỗ trợ hiển thị thông số thống kê (Số câu đúng/Tổng câu).
   */
  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.outfit(color: color, fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
