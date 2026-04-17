import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/theme.dart';
import '../controllers/essay_controller.dart';
import 'essay_list_view.dart';

/**
 * Giao diện Luyện viết (EssayView).
 * Cung cấp không gian soạn thảo bài luận với các tính năng:
 * - Chọn chủ đề bài viết.
 * - Đếm số lượng từ thời gian thực.
 * - Gửi bài luận để AI/Hệ thống phân tích lỗi ngữ pháp và chính tả.
 * - Xem phản hồi và ghi chú ngay tại màn hình viết.
 * - Truy cập lịch sử các bài viết cũ.
 */
class EssayView extends StatelessWidget {
  final EssayController controller = Get.find<EssayController>();
  final TextEditingController _essayController = TextEditingController();

  EssayView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Luyện Viết',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        backgroundColor: AppTheme.color_appbar, // AppBar color
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppTheme.textPrimary,
            size: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            // --- Phần 1: Lựa chọn chủ đề ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Icon(Icons.topic_rounded, color: AppTheme.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(() => DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedTopic.value,
                        onChanged: (value) {
                          if (value != null) {
                            controller.selectedTopic.value = value;
                            controller.essayText.value = '';
                            _essayController.clear(); // Xóa văn bản cũ khi đổi chủ đề
                          }
                        },
                        items: ['General', 'Technology', 'Environment', 'Education', 'Health']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            )),
                          );
                        }).toList(),
                        isExpanded: true,
                      ),
                    )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- Phần 2: Trình soạn thảo văn bản ---
            SizedBox(
              height: 350,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.border.withOpacity(0.5)),
                    ),
                    child: TextField(
                      controller: _essayController,
                      onChanged: (value) => controller.essayText.value = value,
                      maxLines: null,
                      expands: true,
                      decoration: InputDecoration(
                        hintText: 'Bắt đầu viết bài tại đây...',
                        hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.5)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(20),
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  // Bộ đếm số từ hiển thị ở góc dưới bên phải
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Obx(() {
                      final text = controller.essayText.value.trim();
                      final words = text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$words từ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // --- Phần 3: Các nút chức năng ---
            Row(
              children: [
                Expanded(
                  child: Obx(() => ElevatedButton.icon(
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.analyzeAndSaveEssay(),
                    icon: controller.isLoading.value 
                      ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(Icons.psychology_rounded, size: 20),
                    label: Text('Phân tích'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  )),
                ),
                const SizedBox(width: 12),
                // Nút xem Lịch sử bài viết
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: IconButton(
                    onPressed: () => Get.to(() => EssayListView()),
                    icon: Icon(Icons.history_rounded, color: AppTheme.primary),
                    tooltip: 'Lịch sử bài viết',
                  ),
                ),
              ],
            ),

            // --- Phần 4: Hiển thị phản hồi từ hệ thống/giáo viên ---
            Obx(() => controller.feedback.value.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Color(0xFFEEF2FF), // Indigo tint
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Color(0xFFC7D2FE)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.tips_and_updates_rounded, color: Color(0xFF4F46E5), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Ghi chú từ giáo viên',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.close_rounded, color: Color(0xFF4F46E5), size: 18),
                                onPressed: () => controller.feedback.value = '',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.feedback.value,
                            style: TextStyle(
                              color: Color(0xFF3730A3),
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SizedBox.shrink()),
          ],
        ),
      ),
    ),
  );
}
}
