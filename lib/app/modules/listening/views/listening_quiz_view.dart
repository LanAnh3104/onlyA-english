// ignore_for_file: prefer_const_constructors, library_private_types_in_public_api
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/themes/snackbar.dart';
import '../controllers/listening_controller.dart';

/**
 * Màn hình làm bài tập luyện nghe (ListeningQuizView).
 * Cho phép người dùng trả lời các câu hỏi dựa trên nội dung đã nghe:
 * - Hiển thị danh sách các câu hỏi trắc nghiệm hoặc điền vào chỗ trống.
 * - Kiểm tra đáp án ngay lập tức (Real-time Validation).
 * - Cung cấp phản hồi thị giác (Màu sắc: Xanh/Đỏ) và thông báo (Snackbar).
 * - Cộng điểm vào hệ thống khi trả lời đúng các câu hỏi.
 */
class ListeningQuizView extends StatefulWidget {
  const ListeningQuizView({super.key});

  @override
  _ListeningQuizViewState createState() => _ListeningQuizViewState();
}

class _ListeningQuizViewState extends State<ListeningQuizView> {
  final ListeningController controller = Get.find<ListeningController>();
  
  // Quản lý các ô nhập liệu và kết quả cho từng câu hỏi
  final Map<int, TextEditingController> _controllers = {};
  final Map<int, bool?> _results = {}; // null: Chưa kiểm tra, true: Đúng, false: Sai

  @override
  void dispose() {
    // Giải phóng bộ nhớ cho các controller nhập liệu
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  /**
   * Lấy hoặc tạo mới controller cho ô nhập liệu tại vị trí index.
   */
  TextEditingController _getController(int index) {
    if (!_controllers.containsKey(index)) {
      _controllers[index] = TextEditingController();
    }
    return _controllers[index]!;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final lesson = controller.selectedLesson.value;
      if (lesson == null) return const Scaffold(body: Center(child: Text('Không có dữ liệu')));

      // Xử lý nạp danh sách các phần (Sections) của bài học
      final rawSections = lesson['sections'];
      List<dynamic> sections = [];
      if (rawSections is List) {
        sections = rawSections;
      } else if (rawSections is Map) {
        final sortedEntries = rawSections.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));
        sections = sortedEntries.map((e) => e.value).toList();
      }

      if (sections.isEmpty) return const Scaffold(body: Center(child: Text('Dữ liệu phần học trống')));

      final currentSection = sections[controller.currentSectionIndex.value] as Map<String, dynamic>;
      final questions = currentSection['questions'] as List<dynamic>? ?? [];

      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.background,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Get.back(),
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
          ),
          title: Text(
            'Kiểm tra mức độ hiểu',
            style: GoogleFonts.outfit(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            // Thẻ hướng dẫn làm bài
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: AppTheme.primary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Dựa trên đoạn hội thoại vừa nghe, hãy trả lời các câu hỏi dưới đây.',
                      style: GoogleFonts.outfit(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            
            // Danh sách các câu hỏi
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(24),
                physics: const BouncingScrollPhysics(),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final q = questions[index];
                  final textController = _getController(index);
                  final isCorrect = _results[index];
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                      border: Border.all(
                        color: isCorrect == null 
                            ? AppTheme.border.withOpacity(0.5)
                            : (isCorrect ? AppTheme.success : AppTheme.error).withOpacity(0.5),
                        width: isCorrect == null ? 1 : 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hàng: Số thứ tự câu hỏi và Nội dung câu hỏi
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isCorrect == null 
                                    ? AppTheme.primary 
                                    : (isCorrect ? AppTheme.success : AppTheme.error),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                q['question'],
                                style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                              ),
                            ),
                            if (isCorrect != null)
                              Icon(
                                isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                color: isCorrect ? AppTheme.success : AppTheme.error,
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Ô nhập câu trả lời
                        TextField(
                          controller: textController,
                          style: GoogleFonts.outfit(color: AppTheme.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'Nhập câu trả lời của bạn...',
                            hintStyle: GoogleFonts.outfit(color: AppTheme.textSecondary.withOpacity(0.5), fontSize: 14),
                            filled: true,
                            fillColor: AppTheme.background.withOpacity(0.5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          onChanged: (_) {
                            // Xóa kết quả kiểm tra cũ khi người dùng thay đổi câu trả lời
                            if (_results[index] != null) {
                              setState(() => _results.remove(index));
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        // Hiển thị đáp án đúng nếu trả lời sai
                        if (isCorrect == false)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              'Đáp án chính xác: ${q['answer']}',
                              style: GoogleFonts.outfit(color: AppTheme.error, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        // Nút kiểm tra đáp án cho từng câu
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final userAns = textController.text.trim().toLowerCase();
                              final correctAns = q['answer'].toString().toLowerCase();
                              
                              setState(() {
                                if (userAns == correctAns) {
                                  _results[index] = true;
                                  controller.incrementScore(); // Cộng điểm thưởng
                                  SnackBarCustom.GetSnackBarSuccess(
                                    title: 'Chính xác! ✨', 
                                    content: 'Bạn đã trả lời đúng câu này.', 
                                  );
                                } else {
                                  _results[index] = false;
                                  SnackBarCustom.GetSnackBarWarning(
                                    title: 'Chưa chính xác 💡', 
                                    content: 'Hãy kiểm tra lại câu trả lời hoặc xem đáp án.', 
                                  );
                                }
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (isCorrect == null)
                                  ? AppTheme.primary.withOpacity(0.1)
                                  : (isCorrect ? AppTheme.success.withOpacity(0.1) : AppTheme.error.withOpacity(0.1)),
                              foregroundColor: (isCorrect == null)
                                  ? AppTheme.primary
                                  : (isCorrect ? AppTheme.success : AppTheme.error),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              isCorrect == null ? 'Kiểm tra' : (isCorrect ? 'Đã chính xác' : 'Thử lại'),
                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        // Nút chuyển sang phần tiếp theo hoặc kết thúc bài học
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -4)),
            ],
          ),
          child: ElevatedButton(
            onPressed: () => controller.nextSection(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              shadowColor: AppTheme.primary.withOpacity(0.3),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'TIẾP TỤC',
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded),
              ],
            ),
          ),
        ),
      );
    });
  }
}
