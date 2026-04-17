import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/flashcard_controller.dart';

/**
 * Giao diện Trắc nghiệm Flashcard (FlashcardQuizView).
 * Thực hiện chức năng kiểm tra kiến thức dựa trên danh sách từ vựng:
 * - Hiển thị định nghĩa của một từ ngẫu nhiên.
 * - Cung cấp 4 lựa chọn (Đáp án đúng và 3 đáp án nhiễu).
 * - Theo dõi tiến độ hoàn thành bộ từ qua thanh Progress bar.
 * - Tương tác với controller để kiểm tra kết quả và cộng điểm.
 */
class FlashcardQuizView extends GetView<FlashcardController> {
  const FlashcardQuizView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Kiểm tra kiến thức', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5FBDFF),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        // Tranh lỗi nếu danh sách flashcard bị rỗng bất ngờ
        if (controller.flashcards.isEmpty) return const Center(child: Text("Hệ thống chưa có dữ liệu!"));
        
        // Lấy thông tin từ vựng hiện tại trong Quiz
        final currentCard = controller.flashcards[controller.quizIndex.value];
        // Tính toán thanh tiến trình
        final progress = (controller.quizIndex.value + 1) / controller.flashcards.length;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // --- Thanh tiến trình ---
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF624E88)),
              ),
              const SizedBox(height: 10),
              Text(
                'Câu hỏi ${controller.quizIndex.value + 1}/${controller.flashcards.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              
              // --- Thẻ câu hỏi (Hiển thị định nghĩa) ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EFFF),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                  ],
                ),
                child: Column(
                  children: [
                    const Text('Định nghĩa này tương ứng với từ nào?', style: TextStyle(color: Colors.black54, fontSize: 14)),
                    const SizedBox(height: 16),
                    Text(
                      // Lấy phần định nghĩa sau dấu ":"
                      currentCard['description']?.toString().split(':').last.trim() ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF624E88)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              
              // --- Danh sách 4 nút lựa chọn đáp án ---
              ...controller.quizOptions.map((option) => Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ElevatedButton(
                  onPressed: () => controller.checkAnswer(option), // Gọi hàm kiểm tra kết quả
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF5FBDFF), width: 2),
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    option, // Hiển thị từ vựng tiếng Anh
                    style: const TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              )),
              
              const Spacer(flex: 2),
            ],
          ),
        );
      }),
    );
  }
}
