import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Hội viên VIP (AdminVipManageView).
 */
class AdminVipManageView extends GetView<AdminController> {
  const AdminVipManageView({super.key});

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
                'Quản lý VIP',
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
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    'Lịch sử Giao dịch nâng cấp',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          Obx(() {
            if (controller.isLoading.value && controller.adminNotifications.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            final vipNotifications = controller.adminNotifications
                .where((n) => n['type'] == 'payment')
                .toList();

            if (vipNotifications.isEmpty) {
              return SliverFillRemaining(
                child: Center(
                  child: Text('Chưa có yêu cầu VIP nào', style: GoogleFonts.outfit(color: Colors.grey)),
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final note = vipNotifications[index];
                    return _buildVipCard(note);
                  },
                  childCount: vipNotifications.length,
                ),
              ),
            );
          }),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildVipCard(Map<String, dynamic> note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        onTap: () => _showVipDetailDialog(Get.context!, note),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.stars_rounded, color: Colors.amber),
        ),
        title: Text(note['title'] ?? 'VIP Upgrade', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text('Ghi chú: ${note['body']?.toString().split('\n').first ?? ''}', 
          maxLines: 1, 
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      ),
    );
  }

  void _showVipDetailDialog(BuildContext context, Map<String, dynamic> note) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            const Icon(Icons.stars_rounded, color: Colors.amber, size: 48),
            const SizedBox(height: 12),
            Text('Chi tiết yêu cầu VIP', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Tiêu đề:', note['title'] ?? 'N/A'),
            const SizedBox(height: 12),
            _buildDetailRow('Nội dung:', note['body'] ?? 'N/A'),
            const SizedBox(height: 12),
            _buildDetailRow('Ngày gửi:', note['createdAt']?.toString() ?? 'N/A'),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Get.back(),
              child: const Text('Đóng'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, color: Colors.black87)),
      ],
    );
  }
}