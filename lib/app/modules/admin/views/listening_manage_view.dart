import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Luyện nghe (AdminListeningListView).
 */
class AdminListeningListView extends GetView<AdminController> {
  const AdminListeningListView({super.key});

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
                'Phòng Lab Nghe',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFBE123C)],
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
                onPressed: () => controller.seedSpotifyLessons(),
                icon: const Icon(Icons.bolt, color: Colors.amber),
                label: const Text('Seed AI', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),

          Obx(() {
            if (controller.isLoading.value && controller.adminListeningLessons.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final lesson = controller.adminListeningLessons[index];
                    return _buildLessonCard(lesson);
                  },
                  childCount: controller.adminListeningLessons.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLessonCard(Map<String, dynamic> lesson) {
    int sectionCount = 0;
    if (lesson['sections'] is Map) {
      sectionCount = (lesson['sections'] as Map).length;
    } else if (lesson['sections'] is List) {
      sectionCount = (lesson['sections'] as List).length;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Text(lesson['title'] ?? 'No Title', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text('Số phân đoạn: $sectionCount', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 22, color: Colors.blue),
              onPressed: () => _showAddEditDialog(Get.context!, lesson: lesson),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 22, color: Colors.red),
              onPressed: () => controller.deleteAdminListeningLesson(lesson['id']),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, {Map<String, dynamic>? lesson}) {
    final isEdit = lesson != null;
    final titleC = TextEditingController(text: lesson?['title']);
    
    // Parse sections
    List<Map<String, dynamic>> sections = [];
    if (isEdit && lesson['sections'] != null) {
      if (lesson['sections'] is Map) {
        (lesson['sections'] as Map).forEach((k, v) => sections.add(Map<String, dynamic>.from(v)));
      } else if (lesson['sections'] is List) {
        sections = List<Map<String, dynamic>>.from(lesson['sections']);
      }
    } else if (!isEdit) {
      sections.add({'title': '', 'audio': ''});
    }

    Get.dialog(
      StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(isEdit ? 'Sửa bài nghe' : 'Thêm bài nghe', 
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Tiêu đề bài học'),
                  _buildTextField(titleC, 'Ví dụ: Topic Computer'),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text('Các phân đoạn (Sections):', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 12),
                  ...sections.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var section = entry.value;
                    final sTitleC = TextEditingController(text: section['title']);
                    final sAudioC = TextEditingController(text: section['audio']);
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Section ${idx + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              if (sections.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.red),
                                  onPressed: () => setState(() => sections.removeAt(idx)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildLabel('Tên Section'),
                          _buildTextField(sTitleC, 'Ví dụ: Tiêu đề nghe', onChanged: (v) => sections[idx]['title'] = v),
                          const SizedBox(height: 12),
                          _buildLabel('Link Audio (Firebase URL)'),
                          _buildTextField(sAudioC, 'url_audio', onChanged: (v) => sections[idx]['audio'] = v),
                        ],
                      ),
                    );
                  }).toList(),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => setState(() => sections.add({'title': '', 'audio': ''})),
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      label: const Text('Thêm phân đoạn'),
                    ),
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
                      if (isEdit) {
                        controller.updateAdminListeningLesson(lesson['id'], titleC.text, sections);
                      } else {
                        controller.addAdminListeningLesson(titleC.text, sections);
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
        );
      }),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {ValueChanged<String>? onChanged}) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Colors.black26),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}