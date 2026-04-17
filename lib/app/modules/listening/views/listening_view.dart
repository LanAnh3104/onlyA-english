// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/listening_controller.dart';
import '../../../components/states/empty_state.dart';
import '../../../components/states/loading_state.dart';

/**
 * Trang danh sách bài luyện nghe (ListeningPage).
 * Hiển thị toàn bộ các bài học nghe có sẵn trong hệ thống:
 * - Có thanh tìm kiếm theo thời gian thực để lọc bài học.
 * - Phân loại cấp độ bài học theo màu sắc (Dễ - Trung bình - Khó).
 * - Tích hợp các trạng thái hiển thị: Đang tải, Trống, và Không tìm thấy kết quả.
 */
class ListeningPage extends StatelessWidget {
  final ListeningController controller = Get.put(ListeningController());

  ListeningPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Obx(() {
          // --- Xử lý trạng thái Đang tải dữ liệu ---
          if (controller.isLoading.value) {
            return const LoadingStateWidget(itemCount: 5);
          }

          // --- Xử lý trạng thái Danh sách trống (Chưa có dữ liệu từ server) ---
          if (controller.lessons.isEmpty) {
            return EmptyStateWidget(
              title: 'Trống',
              message: 'Hiện chưa có bài luyện nghe nào.',
              icon: Icons.headset_off,
              buttonText: 'Tải lại',
              onButtonPressed: () => controller.loadLessons(),
            );
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // --- Header tùy chỉnh & Thanh tìm kiếm ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Get.back(),
                            icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'Luyện Nghe',
                            style: GoogleFonts.outfit(
                              fontSize: 28,
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Cải thiện kỹ năng nghe của bạn với các bài học đa dạng.',
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Ô nhập liệu tìm kiếm bài học
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          onChanged: (value) => controller.searchQuery.value = value,
                          decoration: InputDecoration(
                            hintText: 'Tìm kiếm bài học...',
                            prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primary),
                            suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty 
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                                  onPressed: () {
                                    controller.searchQuery.value = '';
                                  },
                                )
                              : const SizedBox.shrink()),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              // --- Danh sách các bài học (Lessons) ---
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                sliver: Obx(() {
                  final filtered = controller.filteredLessons;
                  
                  // Hiển thị nếu tìm kiếm không ra kết quả
                  if (filtered.isEmpty && controller.searchQuery.value.isNotEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              'Không tìm thấy bài học nào phù hợp',
                              style: GoogleFonts.outfit(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final lesson = filtered[index];
                        return _buildLessonCard(lesson);
                      },
                      childCount: filtered.length,
                    ),
                  );
                }),
              ),
            ],
          );
        }),
      ),
    );
  }

  /**
   * Thành phần: Thẻ hiển thị thông tin bài học nghe.
   * Hiển thị tiêu đề, cấp độ, thời lượng và nút phát.
   */
  Widget _buildLessonCard(Map<String, dynamic> lesson) {
    final String level = (lesson['level'] ?? 'Intermediate').toString();
    
    // Đồng bộ màu sắc theo cấp độ
    Color levelColor = Colors.blue;
    if (level.contains('Beginner')) levelColor = const Color(0xFF10B981); // Xanh lá - Dễ
    if (level.contains('Intermediate')) levelColor = const Color(0xFF3B82F6); // Xanh dương - Vừa
    if (level.contains('Advanced')) levelColor = const Color(0xFFF59E0B); // Vàng - Khó

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: levelColor.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppTheme.border.withOpacity(0.5)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Thanh màu chỉ định cấp độ bên trái thẻ
            Container(
              width: 8,
              decoration: BoxDecoration(
                color: levelColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  bottomLeft: Radius.circular(24),
                ),
              ),
            ),
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  onTap: () => controller.selectLesson(lesson),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        // Biểu tượng Tai nghe
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: levelColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.headphones_rounded, color: levelColor, size: 28),
                        ),
                        const SizedBox(width: 20),
                        
                        // Thông tin bài học (Tiêu đề, Cấp độ, Thời gian)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson['title'] ?? 'Bài học Listening',
                                style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: levelColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      level,
                                      style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: levelColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '• 10-15 phút',
                                    style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        // Biểu tượng nút Play
                        Icon(Icons.play_circle_fill_rounded, color: levelColor, size: 36),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
