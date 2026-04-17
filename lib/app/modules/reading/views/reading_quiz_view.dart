import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reading_controller.dart';

/**
 * Màn hình bài tập trắc nghiệm (ReadingQuizView).
 * Cho phép người dùng kiểm tra lại kiến thức sau khi đọc văn bản:
 * - Hiển thị danh sách câu hỏi trắc nghiệm liên quan đến bài đọc.
 * - Sử dụng các ô lựa chọn (Radio Buttons) để người dùng chọn đáp án.
 * - Tự động tính toán số câu trả lời đúng khi người dùng nộp bài.
 * - Kết thúc bài học và gửi kết quả về [ReadingController].
 */
class ReadingQuizView extends StatefulWidget {
  const ReadingQuizView({super.key});

  @override
  _ReadingQuizViewState createState() => _ReadingQuizViewState();
}

class _ReadingQuizViewState extends State<ReadingQuizView> {
  final ReadingController controller = Get.find<ReadingController>();
  
  // Lưu trữ các câu trả lời đã chọn theo chỉ số câu hỏi
  final Map<int, String?> _selectedAnswers = {};
  int _score = 0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final reading = controller.selectedReading.value;
      if (reading == null) return const Scaffold(body: Center(child: Text('Không có dữ liệu')));

      // Lấy danh sách câu hỏi từ bài đọc hiện tại
      final questions = reading['questions'] as List<dynamic>? ?? [];

      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Bài tập trắc nghiệm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF5FBDFF),
          centerTitle: true,
          elevation: 0,
        ),
        body: Column(
          children: [
            // Banner hướng dẫn
            Container(
              padding: const EdgeInsets.all(20),
              color: const Color(0xFFF0F9FF),
              child: const Text(
                'Hãy chọn đáp án đúng nhất cho các câu hỏi bên dưới dựa trên nội dung bài đã đọc.',
                style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            
            // Danh sách các câu hỏi (ListView)
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final q = questions[index];
                  final options = List<String>.from(q['options'] ?? []);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 24),
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Câu hỏi ${index + 1}: ${q['question']}',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF624E88)),
                          ),
                          const SizedBox(height: 16),
                          
                          // Hiển thị các phương án trả lời dưới dạng RadioListTile
                          ...options.map((option) {
                            return RadioListTile<String>(
                              title: Text(option),
                              value: option,
                              groupValue: _selectedAnswers[index],
                              activeColor: const Color(0xFF5FBDFF),
                              onChanged: (val) {
                                setState(() {
                                  _selectedAnswers[index] = val; // Lưu đáp án người dùng chọn
                                });
                              },
                            );
                          }),
                        ],
                       ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        
        // Nút nộp bài ở phía dưới cùng
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: () {
              // Quy trình tính điểm số câu đúng
              _score = 0;
              for (int i = 0; i < questions.length; i++) {
                if (_selectedAnswers[i] == questions[i]['answer']) {
                  _score++;
                }
              }
              // Gửi kết quả về Controller để hoàn tất
              controller.finishReading(_score);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF624E88),
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Nộp bài và Kết thúc', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      );
    });
  }
}
