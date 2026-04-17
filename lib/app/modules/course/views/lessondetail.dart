// lesson_detail/views/lesson_detail_view.dart (hoặc bạn có thể để chung thư mục views với first.dart)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/models/lesson_noi.dart';
import 'lesson_feedback_view.dart';

/**
 * Giao diện chi tiết bài học (LessonDetailView).
 * Hiển thị nội dung chi tiết của một bài học đã chọn.
 * Bao gồm: tiêu đề bài học, khung nội dung văn bản và nút chuyển đến phần phản hồi/thảo luận.
 */
class LessonDetailView extends StatelessWidget {
  const LessonDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    // Nhận dữ liệu bài học được truyền từ màn hình danh sách qua Get.arguments
    final LessonModel lesson = Get.arguments;
    
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(lesson.title, 
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Khung hiển thị nội dung bài học
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Nội dung bài học", 
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)
                  ),
                  const SizedBox(height: 12),
                  // Nội dung bài học (văn bản)
                  Text(lesson.content, 
                    style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            // Nút điều hướng đến màn hình Phản hồi của học viên
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Get.to(() => LessonFeedbackView(
                  lessonId: lesson.lessonId ?? 'unknown', 
                  lessonName: lesson.title
                )),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text("Xem phản hồi từ học viên khác"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
