import 'package:flutter/material.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Giao diện danh mục bài học (AdminLessonCategoryView).
 * Màn hình trung gian cho phép Admin chọn loại kỹ năng cần quản lý:
 * - Điều hướng đến quản lý bài học Nghe, Đọc, Viết, Nói.
 * - Phân chia các khu vực quản lý dễ dàng theo từng mã lĩnh vực.
 */
class AdminLessonCategoryView extends StatelessWidget {
  const AdminLessonCategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Quản lý Kho bài học', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B254B),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('Danh mục bài học Content'),
      ),
    );
  }
}