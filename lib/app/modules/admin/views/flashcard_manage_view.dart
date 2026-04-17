import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Flashcards (AdminFlashcardListView).
 */
class AdminFlashcardListView extends GetView<AdminController> {
  const AdminFlashcardListView({super.key});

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
                'Quản lý Flashcards',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF4C1D95)],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _showAddEditDialog(context),
                icon: const Icon(Icons.add_circle_outline, color: Colors.white),
              ),
            ],
          ),

          Obx(() {
            if (controller.isLoading.value && controller.adminFlashcards.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final card = controller.adminFlashcards[index];
                    return _buildCardItem(context, card);
                  },
                  childCount: controller.adminFlashcards.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCardItem(BuildContext context, Map<String, dynamic> card) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Text(card['word'] ?? '', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text(card['description'] ?? '', style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B))),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 22, color: Colors.blue),
              onPressed: () => _showAddEditDialog(context, card: card),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 22, color: Colors.red),
              onPressed: () => controller.deleteAdminFlashcard(card['id']),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, {Map<String, dynamic>? card}) {
    final isEdit = card != null;
    final wordC = TextEditingController(text: card?['word']);
    final descC = TextEditingController(text: card?['description']?.toString().contains(': ') == true ? card!['description'].split(': ').last : card?['description']);
    final typeC = TextEditingController(text: card?['description']?.toString().contains(': ') == true ? card!['description'].split(': ').first : 'Noun');
    final pronC = TextEditingController(text: card?['pronounce']);

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(isEdit ? 'Sửa Flashcard' : 'Thêm Flashcard', 
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel('Từ vựng'),
              _buildTextField(wordC, 'Nhập từ vựng'),
              const SizedBox(height: 16),
              _buildFieldLabel('Từ loại (n., v., adj...)'),
              _buildTextField(typeC, 'Ví dụ: Noun'),
              const SizedBox(height: 16),
              _buildFieldLabel('Phiên nghĩa'),
              _buildTextField(descC, 'Nhập ý nghĩa'),
              const SizedBox(height: 16),
              _buildFieldLabel('Phiên âm'),
              _buildTextField(pronC, 'Ví dụ: /əˌdæptəˈbɪlɪti/'),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(), 
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: Colors.grey),
                  ),
                  child: const Text('Hủy', style: TextStyle(color: Colors.black54)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (isEdit) {
                      controller.updateAdminFlashcard(card['id'], wordC.text, typeC.text, descC.text, pronC.text);
                    } else {
                      controller.addAdminFlashcard(wordC.text, typeC.text, descC.text, pronC.text);
                    }
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Lưu', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: Colors.black26),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.grey)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.withOpacity(0.3))),
      ),
    );
  }
}