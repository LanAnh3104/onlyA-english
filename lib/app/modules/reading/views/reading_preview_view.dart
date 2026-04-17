import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Màn hình xem trước nội dung (ReadingPreviewView).
 * Cung cấp cái nhìn tổng quan về bài đọc trước khi người dùng bắt đầu luyện tập:
 * - Hiển thị tiêu đề bài đọc nổi bật trong phần Header.
 * - Liệt kê thông số: Chủ đề, số lượng từ vựng mới và số lượng câu hỏi kiểm tra.
 * - Giải thích mục tiêu học tập của bài luyện đọc này.
 * - Nút bấm điều hướng để chuyển sang nội dung bài đọc chính thức.
 */
class ReadingPreviewView extends GetView<ReadingController> {
  const ReadingPreviewView({super.key});

  @override
  Widget build(BuildContext context) {
    // Lấy thông tin bài đọc đã chọn từ Controller
    final reading = controller.selectedReading.value;
    if (reading == null) return const Scaffold(body: Center(child: Text('Không có dữ liệu')));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Chi tiết bài đọc', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5FBDFF),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header trang trí với tiêu đề bài đọc
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                color: Color(0xFF5FBDFF),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.menu_book, size: 72, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    reading['title'] ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Thông tin bài đọc'),
                  const SizedBox(height: 16),
                  
                  // Thẻ tóm tắt các thông số của bài học
                  _buildInfoCard(
                    items: [
                      _buildInfoItem(Icons.topic, 'Chủ đề: Tiếng Anh giao tiếp'),
                      _buildInfoItem(Icons.spellcheck, 'Từ vựng mới: ${reading['vocabulary']?.length ?? 0} từ'),
                      _buildInfoItem(Icons.quiz, 'Câu hỏi: ${reading['questions']?.length ?? 0} câu'),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  _buildSectionTitle('Mục tiêu học tập'),
                  const SizedBox(height: 12),
                  const Text(
                    'Bạn sẽ được đọc một đoạn văn ngắn, học các từ vựng mới xuất hiện và trả lời các câu hỏi để kiểm tra khả năng đọc hiểu của mình.',
                    style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        child: ElevatedButton(
          onPressed: () => Get.toNamed(AppRoutes.READING_CONTENT),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5FBDFF),
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 4,
          ),
          child: const Text('Bắt đầu đọc ngay', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  /**
   * Widget tiêu đề của từng phần thông tin.
   */
  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF624E88)));
  }

  /**
   * Thẻ chứa các mục thông tin chính của bài đọc.
   */
  Widget _buildInfoCard({required List<Widget> items}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(children: items),
    );
  }

  /**
   * Từng mục thông tin cụ thể (Icon + Label).
   */
  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 22, color: const Color(0xFF5FBDFF)),
          const SizedBox(width: 16),
          Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
