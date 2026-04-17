import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Màn hình tóm tắt kết quả (ReadingSummaryView).
 * Hiển thị sau khi người dùng hoàn thành toàn bộ bài đọc và bài kiểm tra:
 * - Thông báo chúc mừng hoàn thành bài học.
 * - Hiển thị điểm số đạt được và tên bài đọc đã học.
 * - Cung cấp tùy chọn điều hướng: Quay về trang chủ hoặc Luyện tập lại bài này.
 */
class ReadingSummaryView extends GetView<ReadingController> {
  const ReadingSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F9FF),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Biểu tượng huy hiệu chúc mừng
              const Icon(Icons.workspace_premium, size: 120, color: Color(0xFF5FBDFF)),
              const SizedBox(height: 24),
              const Text(
                'Hoàn thành bài đọc!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF624E88)),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tuyệt vời! Bạn đã hoàn thành toàn bộ nội dung luyện đọc và kiểm tra kiến thức.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 48),
              
              // Thẻ thống kê điểm và thông tin bài học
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
                    _buildStat('Điểm số', '${controller.readingScore.value}', Colors.green),
                    _buildStat('Bài đọc', controller.selectedReading.value?['title'] ?? '', Colors.blueAccent),
                  ],
                ),
              ),
              const SizedBox(height: 64),
              
              // Nút điều hướng chính
              ElevatedButton(
                onPressed: () {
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
              
              // Tùy chọn học lại
              TextButton(
                onPressed: () {
                  Get.offNamed(AppRoutes.READING_PREVIEW);
                },
                child: const Text('Đọc lại lần nữa', style: TextStyle(color: Color(0xFF5FBDFF), fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /**
   * Widget hiển thị một mục thống kê (Nhãn + Giá trị).
   */
  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 8),
        Text(
          value, 
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold), 
          maxLines: 1, 
          overflow: TextOverflow.ellipsis
        ),
      ],
    );
  }
}
