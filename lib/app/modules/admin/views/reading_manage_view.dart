import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Luyện đọc (AdminReadingListView).
 */
class AdminReadingListView extends GetView<AdminController> {
  const AdminReadingListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF0F172A),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Thư viện Bài đọc',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFB45309)],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _showAddEditDialog(Get.context!),
                icon: const Icon(Icons.add, color: Colors.white),
              ),
              TextButton.icon(
                onPressed: () => controller.seedReadingLessons(),
                icon: const Icon(Icons.psychology, color: Colors.amber),
                label: const Text('Gen AI', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),

          Obx(() {
            if (controller.isLoading.value && controller.adminReadingLessons.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final reading = controller.adminReadingLessons[index];
                    return _buildReadingCard(reading);
                  },
                  childCount: controller.adminReadingLessons.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildReadingCard(Map<String, dynamic> reading) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Text(reading['title'] ?? 'No Title', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text('Level: ${reading['level'] ?? 'N/A'}', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 22, color: Colors.blue),
              onPressed: () => _showAddEditDialog(Get.context!, reading: reading),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 22, color: Colors.red),
              onPressed: () => controller.deleteAdminReadingLesson(reading['id']),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, {Map<String, dynamic>? reading}) {
    final isEdit = reading != null;
    final titleC = TextEditingController(text: reading?['title']);
    final levelC = TextEditingController(text: reading?['level']);
    final contentC = TextEditingController(text: reading?['content']);
    final translationC = TextEditingController(text: reading?['translation']);

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(isEdit ? 'Sửa bài đọc' : 'Thêm bài đọc', 
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Tiêu đề'),
                _buildTextField(titleC, 'Ví dụ: Vẻ đẹp của mùa thu'),
                const SizedBox(height: 16),
                _buildLabel('Cấp độ (B1, B2...)'),
                _buildTextField(levelC, 'Beginner/Intermediate/Advanced'),
                const SizedBox(height: 16),
                _buildLabel('Nội dung tiếng Anh'),
                _buildTextField(contentC, 'Nhập nội dung tiếng Anh...', maxLines: 5),
                const SizedBox(height: 16),
                _buildLabel('Bản dịch tiếng Việt'),
                _buildTextField(translationC, 'Nhập bản dịch tiếng Việt...', maxLines: 5),
                const SizedBox(height: 8),
                Text(
                  'Ghi chú: Vocab & Questions sẽ được hỗ trợ cập nhật trong bản CMS nâng cao.',
                  style: GoogleFonts.outfit(fontSize: 11, color: Colors.black38, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Hủy', style: TextStyle(color: Colors.black54)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final data = {
                      'title': titleC.text,
                      'level': levelC.text,
                      'content': contentC.text,
                      'translation': translationC.text,
                    };
                    if (isEdit) {
                      controller.updateAdminReadingLesson(reading['id'], data);
                    } else {
                      controller.addAdminReadingLesson(data);
                    }
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  child: const Text('Lưu', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Colors.black26),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}