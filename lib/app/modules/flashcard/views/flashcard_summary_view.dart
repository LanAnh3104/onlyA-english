import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/flashcard_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Giao diện Tổng kết Flashcard (FlashcardSummaryView).
 * Hiển thị kết quả sau khi người dùng hoàn thành một phiên luyện tập:
 * - Thống kê số câu đúng, tổng số câu và tỉ lệ phần trăm chính xác.
 * - Cung cấp tùy chọn để quay lại trang chủ hoặc học lại bộ từ này.
 */
class FlashcardSummaryView extends GetView<FlashcardController> {
  const FlashcardSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0EFFF),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Biểu tượng hoàn thành (Ngôi sao/Cúp)
              const Icon(Icons.stars_rounded, size: 120, color: Color(0xFF624E88)),
              const SizedBox(height: 24),
              const Text(
                'Chúc mừng!',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF624E88)),
              ),
              const SizedBox(height: 12),
              const Text(
                'Bạn đã hoàn thành buổi học hôm nay.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
              const SizedBox(height: 48),
              
              // --- Bảng thống kê điểm số ---
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat('Đúng', '${controller.quizScore.value}', Colors.green),
                    _buildStat('Tổng', '${controller.flashcards.length}', Colors.blueAccent),
                    // Tỉ lệ phần trăm chính xác
                    _buildStat('Tỉ lệ', '${((controller.quizScore.value / controller.flashcards.length) * 100).toInt()}%', Colors.orange),
                  ],
                ),
              ),
              const SizedBox(height: 64),
              
              // --- Các nút điều hướng ---
              ElevatedButton(
                onPressed: () {
                  controller.resetQuiz(); // Reset trạng thái trước khi về Home
                  Get.offAllNamed(AppRoutes.HOME);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF624E88),
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Về trang chủ', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              // Nút để bắt đầu lại Quiz ngay lập tức
              TextButton(
                onPressed: () {
                  controller.startQuiz();
                },
                child: const Text('Học lại lần nữa', style: TextStyle(color: Color(0xFF624E88), fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /**
   * Thành phần: Một ô hiển thị thông số (Nhãn và giá trị).
   */
  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
