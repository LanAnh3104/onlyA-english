import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/course_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/**
 * Giao diện Phản hồi Bài học (LessonFeedbackView).
 * Cho phép học viên xem các nhận xét từ người khác và gửi nhận xét cá nhân về một bài học.
 * Tích hợp luồng dữ liệu thời gian thực từ Firestore để cập nhật danh sách phản hồi.
 */
class LessonFeedbackView extends GetView<CourseController> {
  final String lessonId;    // ID bài học tương ứng
  final String lessonName;  // Tên bài học để hiển thị trên AppBar

  const LessonFeedbackView({
    super.key, 
    required this.lessonId, 
    required this.lessonName
  });

  @override
  Widget build(BuildContext context) {
    // Kích hoạt việc lắng nghe các phản hồi của bài học này trong controller
    controller.getFeedbacks(lessonId);
    
    final TextEditingController feedbackController = TextEditingController();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Nhận xét: $lessonName', 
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
      body: Column(
        children: [
          // Danh sách các phản hồi của học viên
          Expanded(
            child: Obx(() {
              if (controller.lessonFeedbacks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('Chưa có nhận xét nào cho bài học này.', 
                        style: TextStyle(color: Colors.grey[500])
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.lessonFeedbacks.length,
                itemBuilder: (context, index) {
                  final feedback = controller.lessonFeedbacks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: AppTheme.primary.withOpacity(0.1),
                                child: const Icon(Icons.person, size: 16, color: AppTheme.primary),
                              ),
                              const SizedBox(width: 8),
                              Text(feedback['userName'] ?? 'Học viên', 
                                style: const TextStyle(fontWeight: FontWeight.bold)
                              ),
                              const Spacer(),
                              // Hiển thị thời gian phản hồi định dạng thân thiện (VD: 5 phút trước)
                              Text(_formatDate(feedback['timestamp']), 
                                style: const TextStyle(fontSize: 12, color: Colors.grey)
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(feedback['content'] ?? ''),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          // Thanh nhập liệu phía dưới cùng
          _buildInputArea(feedbackController),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Ô nhập thông tin phản hồi và nút gửi.
   */
  Widget _buildInputArea(TextEditingController textController) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: textController,
              decoration: InputDecoration(
                hintText: 'Nhập nhận xét của bạn...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: AppTheme.primary,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: () {
                if (textController.text.trim().isNotEmpty) {
                  controller.submitFeedback(lessonId, textController.text.trim());
                  textController.clear();
                  FocusManager.instance.primaryFocus?.unfocus();
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Hàm hỗ trợ: Định dạng Timestamp từ Firestore sang chuỗi thời gian hiển thị dễ đọc.
   */
  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Vừa xong';
    final date = (timestamp as Timestamp).toDate();
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) return 'Vừa xong';
    if (difference.inHours < 1) return '${difference.inMinutes} phút trước';
    if (difference.inDays < 1) return '${difference.inHours} giờ trước';
    return '${date.day}/${date.month}';
  }
}
