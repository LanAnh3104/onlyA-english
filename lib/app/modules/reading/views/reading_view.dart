import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/reading_controller.dart';
import '../../../components/states/empty_state.dart';
import '../../../components/states/loading_state.dart';

/**
 * Màn hình danh sách bài luyện Đọc (ReadingView).
 * Cho phép người dùng tìm kiếm và lựa chọn các chủ đề luyện đọc hiểu:
 * - Hiển thị danh sách các bài tập đọc được lấy từ hệ thống.
 * - Hỗ trợ thanh tìm kiếm thời gian thực để lọc bài đọc theo tiêu đề.
 * - Phân loại cấp độ bài đọc (Beginner, Intermediate, Advanced) bằng màu sắc trực quan.
 * - Xử lý các trạng thái giao diện: Đang tải (Loading), Trống (Empty), và Không tìm thấy (No Search Results).
 */
class ReadingView extends StatelessWidget {
  ReadingView({super.key});

  final ReadingController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text(
          'Luyện Đọc',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        backgroundColor: AppTheme.color_appbar,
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
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Obx(() {
          // 1. Trạng thái đang tải dữ liệu
          if (controller.isLoading.value) {
            return LoadingStateWidget(itemCount: 4);
          }

          // 2. Trạng thái danh sách trống (Không có dữ liệu trong Database)
          if (controller.readings.isEmpty) {
            return EmptyStateWidget(
              title: 'Trống',
              message: 'Hiện chưa có bài luyện đọc nào.',
              icon: Icons.menu_book_rounded,
              buttonText: 'Tải lại',
              onButtonPressed: () => controller.loadReadings(),
            );
          }

          final filtered = controller.filteredReadings;

          return Column(
            children: [
              // Thanh tìm kiếm (Search Bar)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (value) => controller.searchQuery.value = value,
                    decoration: InputDecoration(
                      hintText: 'Tìm bài luyện đọc...',
                      prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primary),
                      suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty 
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                            onPressed: () => controller.searchQuery.value = '',
                          )
                        : const SizedBox.shrink()),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                  ),
                ),
              ),
              
              // 3. Trạng thái không tìm thấy kết quả phù hợp với từ khóa
              if (filtered.isEmpty && controller.searchQuery.value.isNotEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text(
                          'Không tìm thấy bài đọc nào phù hợp',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // 4. Danh sách bài đọc (ListView)
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final reading = filtered[index];
                      final String level = (reading['level'] ?? 'Beginner').toString();
                      
                      // Cấu hình màu sắc theo cấp độ (Level)
                      Color levelColor = Colors.blue;
                      if (level.contains('Beginner')) levelColor = const Color(0xFF10B981); // Emerald (Dễ)
                      if (level.contains('Intermediate')) levelColor = const Color(0xFF3B82F6); // Blue (Trung bình)
                      if (level.contains('Advanced')) levelColor = const Color(0xFFF59E0B); // Amber (Khó)

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: levelColor.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          border: Border.all(color: AppTheme.border.withOpacity(0.5)),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            children: [
                              // Thanh màu bên trái chỉ định cấp độ
                              Container(
                                width: 6,
                                decoration: BoxDecoration(
                                  color: levelColor,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(20),
                                    bottomLeft: const Radius.circular(20),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(20),
                                    bottomRight: Radius.circular(20),
                                  ),
                                  onTap: () => controller.selectReading(reading),
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Row(
                                      children: [
                                        // Biểu tượng đại diện (Icon)
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: levelColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Icon(Icons.menu_book_rounded, color: levelColor, size: 24),
                                        ),
                                        const SizedBox(width: 16),
                                        // Nội dung chính của thẻ (Tên bài & Cấp độ)
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                reading['title'] ?? 'Bài đọc mới',
                                                style: TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppTheme.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: levelColor.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  level,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: levelColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary.withOpacity(0.5)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
