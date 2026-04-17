// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/listening_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Màn hình xem trước bài học nghe (ListeningPreviewView).
 * Cung cấp thông tin tổng quan trước khi người dùng bắt đầu luyện tập:
 * - Hiển thị tiêu đề, độ dài và cấp độ của bài học.
 * - Tóm tắt những gì người dùng sẽ học được.
 * - Nút "Bắt đầu luyện tập" để chuyển sang màn hình bài nghe thực tế.
 */
class ListeningPreviewView extends GetView<ListeningController> {
  const ListeningPreviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final lesson = controller.selectedLesson.value;
    
    // Xử lý trường hợp không có dữ liệu bài học được chọn
    if (lesson == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: const Center(child: Text('Không có dữ liệu bài học')),
      );
    }

    // Xử lý dữ liệu sections (có thể là List hoặc Map từ Firestore)
    final rawSections = lesson['sections'];
    List<dynamic> sections = [];
    if (rawSections is List) {
      sections = rawSections;
    } else if (rawSections is Map) {
      final sortedEntries = rawSections.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      sections = sortedEntries.map((e) => e.value).toList();
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // AppBar thu phóng với hiệu ứng Gradient
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            leading: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            ),
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, Color(0xFF6366F1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.headphones_rounded, size: 64, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        lesson['title'] ?? '',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Phần nội dung tóm tắt
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tổng quan bài học',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Thẻ thông tin nhanh
                  _buildInfoCard(
                    items: [
                      _InfoItem(Icons.format_list_bulleted_rounded, 'Nội dung: ${sections.length} phần học nghe'),
                      _InfoItem(Icons.timer_outlined, 'Ước tính: 5 - 10 phút tập trung'),
                      _InfoItem(Icons.star_outline_rounded, 'Độ khó: Trung bình (B1-B2)'),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Bạn sẽ học được gì?',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Trong bài học này, bạn sẽ được nghe các đoạn hội thoại thực tế. Sau mỗi đoạn, hãy trả lời các câu hỏi trắc nghiệm để củng cố khả năng hiểu ý chính và chi tiết của mình.',
                    style: GoogleFonts.outfit(
                      color: AppTheme.textSecondary,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 100), 
                ],
              ),
            ),
          ),
        ],
      ),
      // Nút bắt đầu cố định ở phía dưới
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: ElevatedButton(
          onPressed: () => Get.toNamed(AppRoutes.LISTENING_PRACTICE),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            shadowColor: AppTheme.primary.withOpacity(0.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'BẮT ĐẦU LUYỆN TẬP',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.play_arrow_rounded),
            ],
          ),
        ),
      ),
    );
  }

  /**
   * Widget hỗ trợ xây dựng danh sách thông tin bài học.
   */
  Widget _buildInfoCard({required List<_InfoItem> items}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: items.map((item) {
          return Padding(
            padding: EdgeInsets.only(bottom: item == items.last ? 0 : 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, size: 20, color: AppTheme.primary),
                ),
                const SizedBox(width: 16),
                Text(
                  item.text,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/**
 * Lớp model nội bộ cho các mục thông tin.
 */
class _InfoItem {
  final IconData icon;
  final String text;
  _InfoItem(this.icon, this.text);
}
