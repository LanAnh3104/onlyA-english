import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/modules/community/controllers/community_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/**
 * Giao diện Trò chuyện Riêng tư (PrivateChatView).
 * Cho phép người dùng nhắn tin trực tiếp (1:1) với một người dùng khác.
 * Hiển thị luồng tin nhắn thời gian thực và ô nhập liệu.
 */
class PrivateChatView extends GetView<CommunityController> {
  final String otherUserId;      // ID của người nhận tin nhắn
  final String otherUserName;    // Tên hiển thị của người nhận

  const PrivateChatView({
    super.key, 
    required this.otherUserId, 
    required this.otherUserName
  });

  @override
  Widget build(BuildContext context) {
    // Lấy ID người dùng hiện tại và xác định ID phòng chat duy nhất giữa 2 người
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final chatRoomId = controller.getChatRoomId(currentUserId, otherUserId);
    
    // Bắt đầu lắng nghe tin nhắn từ phòng chat này
    controller.listenToMessages(chatRoomId);
    
    final TextEditingController messageController = TextEditingController();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primary.withOpacity(0.1),
              child: const Icon(Icons.person, size: 20, color: AppTheme.primary),
            ),
            const SizedBox(width: 10),
            Text(otherUserName, 
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 18)
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Khu vực hiển thị danh sách tin nhắn, sắp xếp ngược (mới nhất dưới cùng)
          Expanded(
            child: Obx(() {
              if (controller.chatMessages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[200]),
                      const SizedBox(height: 16),
                      const Text('Bắt đầu cuộc trò chuyện mới!', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: controller.chatMessages.length,
                itemBuilder: (context, index) {
                  final msg = controller.chatMessages[index];
                  bool isMe = msg['senderId'] == currentUserId;

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      decoration: BoxDecoration(
                        color: isMe ? AppTheme.primary : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(15),
                          topRight: const Radius.circular(15),
                          bottomLeft: Radius.circular(isMe ? 15 : 0),
                          bottomRight: Radius.circular(isMe ? 0 : 15),
                        ),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
                        ],
                      ),
                      child: Text(
                        msg['text'] ?? '',
                        style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          // Thanh nhập liệu phía dưới cùng
          _buildInputArea(messageController, chatRoomId),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Ô nhập tin nhắn và nút gửi.
   */
  Widget _buildInputArea(TextEditingController textController, String roomId) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: textController,
              decoration: InputDecoration(
                hintText: 'Nhập tin nhắn...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: AppTheme.primary,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: () {
                if (textController.text.trim().isNotEmpty) {
                  controller.sendMessage(roomId, textController.text.trim());
                  textController.clear();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
