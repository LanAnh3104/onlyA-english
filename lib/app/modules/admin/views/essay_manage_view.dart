import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Bài viết luận (AdminEssayManageView).
 */
class AdminEssayManageView extends GetView<AdminController> {
  const AdminEssayManageView({super.key});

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
                'Trung tâm Bài viết',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF0369A1)],
                  ),
                ),
              ),
            ),
          ),

          Obx(() {
            if (controller.isLoading.value && controller.allUserEssays.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final essay = controller.allUserEssays[index];
                    return _buildEssayCard(context, essay);
                  },
                  childCount: controller.allUserEssays.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEssayCard(BuildContext context, Map<String, dynamic> essay) {
    final bool hasFeedback = essay['feedback'] != null && essay['feedback'].toString().isNotEmpty;
    final String dateStr = essay['createdAt'] != null ? 
      (essay['createdAt'] is DateTime ? "${(essay['createdAt'] as DateTime).day}/${(essay['createdAt'] as DateTime).month}/${(essay['createdAt'] as DateTime).year} ${(essay['createdAt'] as DateTime).hour}:${(essay['createdAt'] as DateTime).minute}" : "Unknown date") : "";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        onTap: () => _showEssayDetailDialog(context, essay),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.indigo.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(essay['category'] ?? 'General', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.indigo)),
            ),
            Text(dateStr, style: const TextStyle(fontSize: 10, color: Colors.black45)),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(essay['title'] ?? 'Untitled Essay', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B), fontSize: 15)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 14, color: Colors.black45),
                const SizedBox(width: 4),
                Text('User ID: ${essay['userId']?.substring(0, 8) ?? 'Unknown'}...', style: const TextStyle(fontSize: 11, color: Colors.black45)),
                const Spacer(),
                Icon(hasFeedback ? Icons.check_circle_outline : Icons.pending_outlined, size: 16, color: hasFeedback ? Colors.green : Colors.orange),
                const SizedBox(width: 4),
                Text(hasFeedback ? 'Đã nhận xét' : 'Chờ xử lý', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: hasFeedback ? Colors.green : Colors.orange)),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
          onPressed: () => controller.deleteUserEssay(essay['id']),
        ),
      ),
    );
  }

  void _showEssayDetailDialog(BuildContext context, Map<String, dynamic> essay) {
    final feedbackController = TextEditingController(text: essay['feedback'] ?? '');
    
    Get.dialog(
      AlertDialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(essay['category'] ?? 'General', style: const TextStyle(fontSize: 11, color: Colors.black45)),
                        Text('Chi tiết bài viết', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    )),
                    IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close, color: Colors.black38)),
                  ],
                ),
              ),
              const Divider(),
              
              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('NỘI DUNG', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.grey.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                        child: Text(essay['content'] ?? '', style: GoogleFonts.outfit(fontSize: 14, height: 1.6, color: Colors.black87)),
                      ),
                      const SizedBox(height: 24),
                      Text('NHẬN XÉT CỦA ADMIN', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      
                      // Mock Feedback blocks based on image
                      _buildFeedbackBlock(
                        'Error: Possible spelling mistake found.',
                        'Suggestion: LAN, An, Can, Land, Law'
                      ),
                      _buildFeedbackBlock(
                        "Error: Don't put a space before the full stop.",
                        'Suggestion: .'
                      ),
                      _buildFeedbackBlock(
                        'Error: This word is normally spelled with a hyphen.',
                        'Suggestion: twenty-two'
                      ),
                      
                      const SizedBox(height: 16),
                      _buildLabel('Ghi chú bổ sung'),
                      TextField(
                        controller: feedbackController,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Nhập nhận xét tổng quát...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Footer Action
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateEssayFeedback(essay['id'], feedbackController.text);
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4285F4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Gửi Nhận Xét', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackBlock(String error, String suggestion) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.grey.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(error, style: const TextStyle(fontSize: 11, color: Colors.black87)),
          const SizedBox(height: 4),
          Text(suggestion, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
    );
  }
}