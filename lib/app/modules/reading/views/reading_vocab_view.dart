import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Màn hình từ vựng (ReadingVocabView).
 * Liệt kê danh sách các từ vựng chủ đạo xuất hiện trong bài đọc:
 * - Mỗi từ vựng bao gồm: Từ tiếng Anh, nghĩa tiếng Việt và ví dụ minh họa.
 * - Hỗ trợ biểu tượng phát âm (Placeholder cho tính năng TTS).
 * - Điều hướng người dùng chuyển sang phần kiểm tra đọc hiểu sau khi ôn tập từ vựng.
 */
class ReadingVocabView extends GetView<ReadingController> {
  const ReadingVocabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final reading = controller.selectedReading.value;
      if (reading == null) return const Scaffold(body: Center(child: Text('Không có dữ liệu')));

      // Lấy danh sách từ vựng từ dữ liệu bài đọc
      final vocabulary = reading['vocabulary'] as List<dynamic>? ?? [];

      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Từ vựng trong bài', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF624E88),
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Get.back(),
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: vocabulary.length,
          itemBuilder: (context, index) {
            final vocab = vocabulary[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                title: Text(
                  vocab['word'] ?? '',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF624E88)),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text('Nghĩa: ${vocab['meaning'] ?? ''}', style: const TextStyle(fontSize: 16, color: Colors.black87)),
                    
                    // Hiển thị ví dụ minh họa nếu có
                    if (vocab['example'] != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Ví dụ: ${vocab['example']}', 
                        style: const TextStyle(fontSize: 14, color: Colors.blueGrey, fontStyle: FontStyle.italic)
                      ),
                    ],
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.volume_up, color: Color(0xFF5FBDFF)),
                  onPressed: () {
                    controller.speak(vocab['word'] ?? '');
                  },
                ),
              ),
            );
          },
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: () => Get.toNamed(AppRoutes.READING_QUIZ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF624E88),
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Kiểm tra kiến thức', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      );
    });
  }
}
