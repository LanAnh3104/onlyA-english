// ignore_for_file: use_key_in_widget_constructors, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/flashcard_controller.dart';
import 'widgets/flashcard_widget.dart';
import '../../../components/states/empty_state.dart';
import '../../../components/states/loading_state.dart';

/**
 * Giao diện chính của module Flashcard (FlashcardView).
 * Cung cấp trải nghiệm học từ vựng tương tác cao:
 * - Vuốt (Swipe) để chuyển đổi giữa các thẻ từ vựng qua PageView.
 * - Kéo thả (Drag and Drop) thẻ vào biểu tượng thùng rác để xóa từ vựng.
 * - Nhấn giữ (Long Press) để chỉnh sửa thông tin từ vựng.
 * - Tích hợp trò chơi trắc nghiệm (Quiz) để ôn tập.
 */
class FlashcardView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Khởi tạo hoặc tìm controller quản lý logic flashcard
    final FlashcardController controller = Get.put(FlashcardController());
    return Scaffold(
      backgroundColor: const Color(0xFF7B66F0),
      appBar: AppBar(
        title: Text(
          'Học từ vựng',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        backgroundColor: AppTheme.color_appbar,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          Obx(() {
            // 1. Trạng thái đang tải dữ liệu
            if (controller.isLoading.value) {
              return LoadingStateWidget(itemCount: 3);
            }

            // 2. Trạng thái danh sách trống
            if (controller.flashcards.isEmpty) {
              return EmptyStateWidget(
                title: 'Không có flashcard',
                message: 'Bạn chưa lưu từ vựng nào vào bộ thẻ nhớ của mình.',
                icon: Icons.style_outlined,
                buttonText: 'Thêm từ ngay',
                onButtonPressed: () => controller.addword(),
              );
            }

            // 3. Hiển thị danh sách thẻ dưới dạng PageView (vuốt ngang)
            return PageView.builder(
              controller: controller.pageController,
              onPageChanged: (index) {
                controller.currentIndex.value =
                    index; // Cập nhật chỉ số flashcard hiện tại
              },
              itemCount: controller.flashcards.length,
              itemBuilder: (context, index) {
                final currentFlashcard = controller.flashcards[index];
                return Draggable<Map<String, dynamic>>(
                  data: currentFlashcard,
                  feedback: FlashcardWidget(
                    word: currentFlashcard['word'] ?? 'Từ không xác định',
                    description:
                        currentFlashcard['description'] ?? 'Không có mô tả',
                    pronounce: currentFlashcard['pronounce'] ?? 'Không có',
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0,
                    child: FlashcardWidget(
                      word: currentFlashcard['word'] ?? 'Từ không xác định',
                      description:
                          currentFlashcard['description'] ?? 'Không có mô tả',
                      pronounce: currentFlashcard['pronounce'] ?? 'Không có',
                    ),
                  ),
                  child: GestureDetector(
                    onLongPress: () {
                      // Nhấn giữ để mở hộp thoại chỉnh sửa từ vựng
                      controller.updateWord(
                        currentFlashcard['id'],
                          currentFlashcard['word'],
                          currentFlashcard['description']
                              .toString()
                              .split(RegExp(r':'))[0],
                          currentFlashcard['description']
                              .toString()
                              .split(RegExp(r':'))[1]
                              .trim(),
                          currentFlashcard['pronounce']);
                    },
                    child: FlashcardWidget(
                      word: currentFlashcard['word'] ?? 'Từ không xác định',
                      description:
                          currentFlashcard['description'] ?? 'Không có mô tả',
                      pronounce: currentFlashcard['pronounce'] ?? 'Không có',
                    ),
                  ),
                );
              },
            );
          }),
          // --- Nút điều hướng Trái/Phải (Dành cho người dùng không muốn vuốt) ---
          Positioned(
            top: MediaQuery.of(context).size.height * 0.45,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() => controller.currentIndex.value > 0 
                    ? _buildNavButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onPressed: () => controller.pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                      )
                    : const SizedBox(width: 50),
                  ),
                  Obx(() => controller.currentIndex.value < controller.flashcards.length - 1
                    ? _buildNavButton(
                        icon: Icons.arrow_forward_ios_rounded,
                        onPressed: () => controller.pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                      )
                    : const SizedBox(width: 50),
                  ),
                ],
              ),
            ),
          ),

          // --- Thùng rác (DragTarget): Kéo thẻ vào đây để XÓA ---
          Positioned(
            bottom: 15,
            left: 20,
            child: DragTarget<Map<String, dynamic>>(
              onWillAccept: (data) => true,
              onAccept: (data) {
                controller.deleteFlashcard(data['id']);
              },
              builder: (context, candidateData, rejectedData) {
                return Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 30,
                  ),
                );
              },
            ),
          ),
          // --- Nút Kiểm tra (Bắt đầu Quiz) ---
          Positioned(
            bottom: 15,
            right: 20,
            child: Obx(() {
              // Chỉ hiện nút Quiz khi đã xem qua ít nhất 1 từ
              if (controller.flashcards.isEmpty) return const SizedBox.shrink();
              
              return ElevatedButton.icon(
                onPressed: () => controller.startQuiz(),
                icon: const Icon(Icons.quiz, color: Colors.white),
                label: const Text('Kiểm tra', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF624E88),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: controller.addword,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildNavButton({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
