import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Luyện nói (AdminSpeakingManageView).
 */
class AdminSpeakingManageView extends GetView<AdminController> {
  const AdminSpeakingManageView({super.key});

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
                'Phòng Luyện nói',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF059669)],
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
                onPressed: () => controller.seedSpeakingTopics(),
                icon: const Icon(Icons.mic, color: Colors.amber),
                label: const Text('Seed AI', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),

          Obx(() {
            if (controller.isLoading.value && controller.adminSpeakingTopics.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final topic = controller.adminSpeakingTopics[index];
                    return _buildTopicCard(topic);
                  },
                  childCount: controller.adminSpeakingTopics.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTopicCard(Map<String, dynamic> topic) {
    final vocabCount = (topic['vocabulary'] as List?)?.length ?? 0;
    final sentenceCount = (topic['sentences'] as List?)?.length ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            topic['imageUrl'] ?? '',
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(
              width: 60,
              height: 60,
              color: Colors.green.withOpacity(0.1),
              child: const Icon(Icons.record_voice_over, color: Colors.green),
            ),
          ),
        ),
        title: Text(topic['topicName'] ?? 'No Name', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text('$vocabCount từ, $sentenceCount câu', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 22, color: Colors.blue),
              onPressed: () => _showAddEditDialog(Get.context!, topic: topic),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 22, color: Colors.red),
              onPressed: () => controller.deleteSpeakingTopic(topic['id']),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, {Map<String, dynamic>? topic}) {
    final isEdit = topic != null;
    final nameC = TextEditingController(text: topic?['topicName']);
    final imgC = TextEditingController(text: topic?['imageUrl']);
    final vocabC = TextEditingController(text: (topic?['vocabulary'] as List?)?.join(', '));
    final sentencesC = TextEditingController(text: (topic?['sentences'] as List?)?.join('\n'));
    final paraC = TextEditingController(text: topic?['paragraph']);

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(isEdit ? 'Sửa Chủ đề nói' : 'Thêm Chủ đề nói', 
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Tên chủ đề'),
                _buildTextField(nameC, 'Ví dụ: Thời quen hàng ngày'),
                const SizedBox(height: 16),
                _buildLabel('URL Ảnh'),
                _buildTextField(imgC, 'https://...'),
                const SizedBox(height: 16),
                _buildLabel('Từ vựng (cách nhau bởi dấu phẩy)'),
                _buildTextField(vocabC, 'Routine, Schedule, Morning...', maxLines: 2),
                const SizedBox(height: 16),
                _buildLabel('Câu mẫu (mỗi câu 1 dòng)'),
                _buildTextField(sentencesC, 'I wake up at 6 AM...', maxLines: 3),
                const SizedBox(height: 16),
                _buildLabel('Đoạn văn'),
                _buildTextField(paraC, 'Nhập nội dung đoạn văn...', maxLines: 4),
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
                    final name = nameC.text.trim();
                    final img = imgC.text.trim();
                    final vocab = vocabC.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                    final sentences = sentencesC.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                    final para = paraC.text.trim();

                    if (isEdit) {
                      controller.updateSpeakingTopic(topic['id'], name, img, vocab, sentences, para);
                    } else {
                      controller.addSpeakingTopic(name, img, vocab, sentences, para);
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