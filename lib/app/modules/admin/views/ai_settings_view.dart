import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện cấu hình AI (AdminAISettingsView).
 */
class AdminAISettingsView extends GetView<AdminController> {
  const AdminAISettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController promptController = TextEditingController();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('Cấu hình AI Buddy', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: const Color(0xFF10B981).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.smart_toy_rounded, color: Color(0xFF10B981), size: 28),
                      ),
                      const SizedBox(width: 12),
                      Text('System Prompt', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Đây là lời nhắc hệ thống định hình tính cách và cách phản hồi của AI Buddy.',
                    style: GoogleFonts.outfit(color: const Color(0xFF64748B), fontSize: 13),
                  ),
                  const SizedBox(height: 24),
                  Obx(() {
                    promptController.text = controller.aiSystemPrompt.value;
                    return TextField(
                      controller: promptController,
                      maxLines: 10,
                      style: GoogleFonts.outfit(color: const Color(0xFF1E293B), fontSize: 14),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        hintText: 'Nhập lời nhắc cho AI...',
                        hintStyle: const TextStyle(color: Colors.black26),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  controller.updateAISystemSettings(promptController.text);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                ),
                child: Text('Lưu cấu hình', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}