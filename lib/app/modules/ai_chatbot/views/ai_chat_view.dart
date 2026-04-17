import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/ai_chat_controller.dart';

/**
 * Giao diện Trò chuyện với AI (AIChatView).
 * Cung cấp giao diện chat thời gian thực với AI Buddy. 
 * Đặc điểm:
 * - Hiển thị tin nhắn dạng bong bóng (bubble).
 * - Hỗ trợ nhập liệu bằng văn bản và giọng nói.
 * - Có lớp phủ (Overlay) khóa tính năng nếu người dùng chưa nâng cấp VIP.
 */
class AIChatView extends GetView<AIChatController> {
  const AIChatView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController _msgController = TextEditingController();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Column(
          children: [
            Text('OnlyA Buddy 🤖', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary)),
            Text('Bạn học thông minh', style: GoogleFonts.outfit(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w500)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Get.back()
        ),
        actions: [
          // Nút xóa toàn bộ lịch sử trò chuyện
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
            onPressed: () => _confirmClearHistory(),
            tooltip: 'Xóa lịch sử',
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Khu vực hiển thị danh sách tin nhắn
              Expanded(
                child: Obx(() => ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(20),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    final msg = controller.messages[index];
                    return _buildMessageBubble(msg);
                  },
                )),
              ),
              // Hiển thị trạng thái khi AI đang xử lý câu trả lời
              Obx(() => controller.isTyping.value 
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(children: [Text('Buddy đang soạn tin...', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey))]),
                  )
                : const SizedBox.shrink()
              ),
              // Thanh nhập liệu (Văn bản + Ghi âm)
              _buildInputArea(_msgController),
            ],
          ),
          
          // Lớp phủ thông báo yêu cầu nâng cấp VIP để sử dụng tính năng AI
          Obx(() {
            final authController = Get.find<AuthController>();
            if (!authController.isVip.value && !authController.isAdmin.value) {
              return _buildVipLockOverlay();
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Lớp phủ khóa tính năng VIP.
   */
  Widget _buildVipLockOverlay() {
    return Container(
      color: Colors.white.withOpacity(0.9),
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 80),
          ),
          const SizedBox(height: 24),
          Text(
            'Tính năng dành cho VIP',
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Chỉ hội viên OnlyA Premium mới có quyền trò chuyện 1:1 không giới hạn với AI Buddy để luyện phát âm và ngữ pháp.',
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(AppRoutes.CHECKOUT),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                'NÂNG CẤP NGAY',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Quay lại', style: TextStyle(color: Colors.grey[600])),
          ),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Bong bóng tin nhắn (Message Bubble).
   */
  Widget _buildMessageBubble(Map<String, dynamic> msg) {
    bool isAI = msg['isAI'];
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: Get.width * 0.75),
        decoration: BoxDecoration(
          color: isAI ? Colors.white : AppTheme.primary,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isAI ? 0 : 20),
            bottomRight: Radius.circular(isAI ? 20 : 0),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
          ]
        ),
        child: Text(
          msg['text'],
          style: TextStyle(color: isAI ? AppTheme.textPrimary : Colors.white, fontSize: 16),
        ),
      ),
    );
  }

  /**
   * Widget thành phần: Khu vực nhập liệu (Input Area).
   */
  Widget _buildInputArea(TextEditingController textController) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
      child: Row(
        children: [
          // Nút bấm Micro để nhập liệu bằng giọng nói
          Obx(() => CircleAvatar(
            backgroundColor: controller.isListening.value ? Colors.redAccent : Colors.grey[200],
            child: IconButton(
              icon: Icon(
                controller.isListening.value ? Icons.stop_rounded : Icons.mic_rounded, 
                color: controller.isListening.value ? Colors.white : AppTheme.primary,
                size: 20
              ),
              onPressed: () => controller.toggleListening(),
            ),
          )),
          const SizedBox(width: 10),
          // Ô nhập văn bản
          Expanded(
            child: TextField(
              controller: textController,
              decoration: InputDecoration(
                hintText: 'Nhập tin nhắn bằng tiếng Anh...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Nút gửi tin nhắn
          CircleAvatar(
            backgroundColor: AppTheme.primary,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: () {
                controller.sendMessage(textController.text);
                textController.clear();
              },
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Hiển thị hộp thoại xác nhận khi người dùng muốn xóa lịch sử chat.
   */
  void _confirmClearHistory() {
    Get.defaultDialog(
      title: 'Xóa lịch sử?',
      middleText: 'Hành động này sẽ xóa toàn bộ nội dung trò chuyện với AI Buddy. Bạn có chắc chắn không?',
      textConfirm: 'Xóa sạch',
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      onConfirm: () {
        controller.clearChatHistory();
        Get.back();
      },
      textCancel: 'Hủy',
    );
  }
}
