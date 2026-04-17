import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Màn hình nội dung bài đọc (ReadingContentView).
 * Hiển thị văn bản tiếng Anh chính của bài học:
 * - Văn bản được trình bày trong khung dễ đọc với khoảng cách dòng hợp lý.
 * - Hỗ trợ tính năng bật/tắt dịch nghĩa tiếng Việt linh hoạt.
 * - Điều hướng người dùng chuyển sang phần học từ vựng sau khi đọc xong.
 */
class ReadingContentView extends StatefulWidget {
  const ReadingContentView({super.key});

  @override
  _ReadingContentViewState createState() => _ReadingContentViewState();
}

class _ReadingContentViewState extends State<ReadingContentView> {
  final ReadingController controller = Get.find<ReadingController>();
  // Trạng thái hiển thị bản dịch tiếng Việt
  bool _showTranslation = false;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final reading = controller.selectedReading.value;
      if (reading == null) return const Scaffold(body: Center(child: Text('Không có dữ liệu')));

      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(reading['title'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          backgroundColor: const Color(0xFF5FBDFF),
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Get.back(),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nội dung bài đọc',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF624E88)),
              ),
              const SizedBox(height: 16),
              
              // Khung hiển thị nội dung tiếng Anh
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Text(
                  reading['content'] ?? '',
                  style: const TextStyle(fontSize: 18, height: 1.8, color: Colors.black87),
                  textAlign: TextAlign.justify,
                ),
              ),
              const SizedBox(height: 24),
              
              // Hàng điều khiển hiển thị bản dịch
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Dịch nghĩa tiếng Việt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Switch(
                    value: _showTranslation,
                    onChanged: (v) => setState(() => _showTranslation = v),
                    activeThumbColor: const Color(0xFF5FBDFF),
                  ),
                ],
              ),
              
              // Phần nội dung dịch (chỉ hiện khi Switch bật)
              if (_showTranslation)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    reading['translation'] ?? '',
                    style: const TextStyle(fontSize: 17, height: 1.6, color: Colors.blueGrey, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.justify,
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: () => Get.toNamed(AppRoutes.READING_VOCAB),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF624E88),
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Học từ vựng mới', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      );
    });
  }
}
