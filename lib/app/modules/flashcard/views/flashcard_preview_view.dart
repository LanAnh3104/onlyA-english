import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/flashcard_controller.dart';
import '../../../components/states/empty_state.dart';
import '../../../components/states/loading_state.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/modules/home/controllers/home_controller.dart';

/**
 * Giao diện Xem trước Flashcard (FlashcardPreviewView).
 * Hiển thị danh sách tất cả các Vocabulary người dùng đã lưu dưới dạng danh sách (List).
 * Đây là màn hình trung gian để người dùng:
 * - Xem nhanh nghĩa và phát âm của các từ.
 * - Xóa bớt các từ không cần thiết.
 * - Nhấn "START LEARNING" để chuyển sang giao diện Flashcard tương tác (FlashcardView).
 */
class FlashcardPreviewView extends GetView<FlashcardController> {
  const FlashcardPreviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Obx(() {
          // 1. Trạng thái đang tải dữ liệu
          if (controller.isLoading.value) {
            return LoadingStateWidget(itemCount: 6);
          }

          // 2. Trạng thái thư viện trống
          if (controller.flashcards.isEmpty) {
            return EmptyStateWidget(
              title: 'Thư viện trống',
              message: 'Hãy thêm một vài từ mới để bắt đầu hành trình học tập của bạn!',
              icon: Icons.library_add_rounded,
              buttonText: 'Thêm từ mới',
              onButtonPressed: () => controller.addword(),
            );
          }

          // 3. Hiển thị tiêu đề và danh sách Vocabulary
          return Column(
            children: [
              _buildHeader(), // Phần đầu trang (Nút quay lại, Tiêu đề, Thêm từ)
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: controller.flashcards.length,
                  itemBuilder: (context, index) {
                    final item = controller.flashcards[index];
                    return _buildFlashcardItem(item); // Từng dòng Vocabulary
                  },
                ),
              ),
              _buildBottomAction(), // Nút "START LEARNING" ở cuối trang
            ],
          );
        }),
      ),
    );
  }

  /**
   * Thành phần: Tiêu đề trang và các nút chức năng nhanh.
   */
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  // Xử lý quay lại trang chủ (Home)
                  if (Get.isRegistered<HomeController>()) {
                    final homeController = Get.find<HomeController>();
                    if (homeController.currentIndex.value != 0) {
                      homeController.backToHome();
                      return;
                    }
                  }
                  Get.back();
                },
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
              ),
              const Spacer(),
              // Nút thêm từ nhanh
              IconButton(
                onPressed: () => controller.addword(),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_rounded, color: AppTheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vocabulary',
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Xem lại danh sách Vocabulary của bạn',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Hiển thị một mục Vocabulary trong danh sách.
   */
  Widget _buildFlashcardItem(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        title: Text(
          item['word'] ?? '',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              item['pronounce'] ?? '', 
              style: GoogleFonts.outfit(color: AppTheme.accent, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 4),
            Text(
              item['description'] ?? '', 
              maxLines: 1, 
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(color: AppTheme.textSecondary),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
          onPressed: () => controller.deleteFlashcard(item['id']),
        ),
      ),
    );
  }

  /**
   * Thành phần: Nút hành động chính để bắt đầu phiên học tập.
   */
  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, AppTheme.background],
        ),
      ),
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => Get.toNamed(AppRoutes.FLASHCARD),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: Text(
            'START STUDYING',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

