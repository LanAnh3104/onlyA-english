import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../models/essay_model.dart';

/**
 * Giao diện Xem toàn bộ Bài luận (FullEssayView).
 * Hiển thị chi tiết một bài luận cụ thể bao gồm nội dung văn bản và phản hồi từ hệ thống.
 * Có xử lý lọc bỏ các ký tự không thuộc bảng mã ASCII để tránh lỗi hiển thị.
 */
class FullEssayView extends StatelessWidget {
  final Essay essay;

  const FullEssayView({super.key, required this.essay});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Bài luận',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
            onPressed: Get.back,
            icon: const Icon(Icons.arrow_back, color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thời gian tạo bài luận
            Text(
              'Thời gian: ${essay.createdAt}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            // Nội dung bài luận (Đã lọc ký tự lạ)
            Text(
              'Nội dung: ${essay.content.replaceAll(RegExp(r'[^\x00-\x7F]'), '')}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            // Phản hồi từ hệ thống (Đã lọc ký tự lạ)
            Text(
              'Phản hồi: ${essay.feedback.replaceAll(RegExp(r'[^\x00-\x7F]'), '')}',
              style: const TextStyle(color: Colors.blueGrey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
