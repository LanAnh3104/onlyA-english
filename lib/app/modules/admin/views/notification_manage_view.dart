import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Thông báo (AdminNotificationManageView).
 */
class AdminNotificationManageView extends GetView<AdminController> {
  const AdminNotificationManageView({super.key});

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
                'Thông báo Hệ thống',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFD97706)],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _showBroadcastDialog(context),
                icon: const Icon(Icons.add_alert_rounded, color: Colors.white),
              ),
            ],
          ),

          Obx(() {
            if (controller.isLoading.value && controller.adminNotifications.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final note = controller.adminNotifications[index];
                    return _buildNotificationCard(note);
                  },
                  childCount: controller.adminNotifications.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(
          note['type'] == 'payment' ? Icons.payments : Icons.notifications_active,
          color: note['type'] == 'payment' ? Colors.green : Colors.orange,
        ),
        title: Text(note['title'] ?? 'System Notice', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text(note['body'] ?? '', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
      ),
    );
  }

  void _showBroadcastDialog(BuildContext context) {
    final titleC = TextEditingController();
    final bodyC = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Gửi Thông báo Toàn hệ thống', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleC, decoration: const InputDecoration(labelText: 'Tiêu đề')),
            const SizedBox(height: 12),
            TextField(controller: bodyC, maxLines: 3, decoration: const InputDecoration(labelText: 'Nội dung')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              controller.sendBroadcastNotification(titleC.text, bodyC.text);
              Get.back();
            },
            child: const Text('Gửi đi'),
          ),
        ],
      ),
    );
  }
}