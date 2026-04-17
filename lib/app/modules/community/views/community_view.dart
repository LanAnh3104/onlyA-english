import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onlya_english/app/modules/community/controllers/community_controller.dart';
import 'package:onlya_english/app/modules/community/views/private_chat_view.dart';

/**
 * Giao diện Cộng đồng (CommunityView).
 * Cung cấp hệ thống Tab để chuyển đổi giữa Diễn đàn bài viết và Trò chuyện trực tiếp.
 */
class CommunityView extends GetView<CommunityController> {
  const CommunityView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: Text('Cộng đồng OnlyA', 
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          bottom: const TabBar(
            labelColor: AppTheme.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppTheme.primary,
            tabs: [
              Tab(text: 'Diễn đàn', icon: Icon(Icons.forum_rounded)),
              Tab(text: 'Trò chuyện', icon: Icon(Icons.chat_bubble_rounded)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ForumTab(), // Tab danh sách bài viết
            ChatTab(),  // Tab danh sách người dùng để nhắn tin
          ],
        ),
        // Nút bấm nhanh để tạo bài viết mới trên diễn đàn
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showCreatePostDialog(context),
          backgroundColor: AppTheme.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  /**
   * Hiển thị hộp thoại để người dùng nhập tiêu đề và nội dung bài viết mới.
   */
  void _showCreatePostDialog(BuildContext context) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    
    Get.dialog(
      AlertDialog(
        title: Text('Tạo bài viết mới', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Tiêu đề'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: 'Nội dung'),
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              controller.createPost(titleController.text, contentController.text, 'Discussion');
              Get.back();
            }, 
            child: const Text('Đăng bài')
          ),
        ],
      ),
    );
  }
}

/**
 * Tab Diễn đàn (ForumTab).
 * Hiển thị danh sách các bài viết thảo luận từ người dùng.
 */
class ForumTab extends GetView<CommunityController> {
  const ForumTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.forumPosts.isEmpty) {
        return const Center(child: Text('Chưa có bài viết nào. Hãy là người đầu tiên!'));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.forumPosts.length,
        itemBuilder: (context, index) {
          final post = controller.forumPosts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thông tin tác giả và thời gian
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primary.withOpacity(0.1),
                        child: const Icon(Icons.person, color: AppTheme.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post['authorName'] ?? 'Ẩn danh', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(_formatDate(post['timestamp']), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Tiêu đề và nội dung tóm tắt
                  Text(post['title'] ?? '', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(post['content'] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 12),
                  // Chỉ số lượt bình luận
                  Row(
                    children: [
                      Icon(Icons.comment_outlined, size: 18, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text('${post['commentsCount'] ?? 0} bình luận', style: TextStyle(color: Colors.grey[600])),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          // Xem chi tiết bài viết
                        }, 
                        child: const Text('Xem thêm')
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  /**
   * Định dạng thời gian từ Firebase Timestamp sang chuỗi hiển thị.
   */
  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Vừa xong';
    final date = (timestamp as Timestamp).toDate();
    return "${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }
}

/**
 * Tab Trò chuyện (ChatTab).
 * Hiển thị danh sách các học viên khác để bắt đầu trò chuyện riêng tư.
 */
class ChatTab extends GetView<CommunityController> {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.users.isEmpty) {
        return const Center(child: Text('Không tìm thấy bạn học nào.'));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.users.length,
        itemBuilder: (context, index) {
          final user = controller.users[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primary.withOpacity(0.1),
                child: const Icon(Icons.person, color: AppTheme.primary),
              ),
              title: Text(user['displayName'] ?? 'Học viên', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(user['email'] ?? ''),
              trailing: const Icon(Icons.chat_bubble_outline, size: 20, color: AppTheme.primary),
              onTap: () => Get.to(() => PrivateChatView(
                otherUserId: user['id'], 
                otherUserName: user['displayName'] ?? 'Học viên'
              )),
            ),
          );
        },
      );
    });
  }
}
