import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/notification_controller.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/**
 * Màn hình danh sách thông báo (NotificationView).
 * Hiển thị các thông báo cá nhân và hệ thống cho người dùng:
 * - Danh sách cuộn với các thẻ thông báo (Card).
 * - Phân biệt thông báo đã đọc và chưa đọc bằng màu nền và dấu chấm đỏ.
 * - Hiển thị biểu tượng và màu sắc động dựa trên loại thông báo (bài học, streak, huy hiệu...).
 * - Xem chi tiết nội dung thông báo qua hộp thoại (Dialog).
 * - Chức năng đánh dấu tất cả là đã đọc.
 */
class NotificationView extends GetView<NotificationController> {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Thông báo', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary), 
          onPressed: () => Get.back()
        ),
        actions: [
          // Nút "Đọc tất cả" chỉ xuất hiện khi có thông báo chưa đọc
          Obx(() => controller.unreadCount.value > 0 
            ? TextButton(
                onPressed: () => controller.markAllAsRead(),
                child: Text('Đọc tất cả', style: GoogleFonts.outfit(color: AppTheme.primary, fontWeight: FontWeight.bold)),
              )
            : const SizedBox.shrink()),
        ],
      ),
      body: Obx(() {
        // Trạng thái khi không có thông báo nào
        if (controller.notifications.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_none, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('Bạn không có thông báo nào.', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        // Danh sách thông báo
        return ListView.builder(
          itemCount: controller.notifications.length,
          itemBuilder: (context, index) {
            final notification = controller.notifications[index];
            final bool isRead = notification['isRead'] ?? false;
            
            return Card(
              color: isRead ? Colors.white : Colors.blue.withOpacity(0.05),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                onTap: () {
                  // Khi nhấn vào: Đánh dấu đã đọc và hiện chi tiết
                  controller.markAsRead(notification['id']);
                  _showNotificationDetail(context, notification);
                },
                leading: CircleAvatar(
                  backgroundColor: _getIconColor(notification['type']),
                  child: Icon(_getIcon(notification['type']), color: Colors.white),
                ),
                title: Text(
                  notification['title'] ?? 'Thông báo',
                  style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['message'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(notification['timestamp']),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                // Dấu chấm đỏ báo hiệu thông báo chưa đọc
                trailing: !isRead
                    ? const CircleAvatar(radius: 5, backgroundColor: Colors.red)
                    : null,
              ),
            );
          },
        );
      }),
    );
  }

  /**
   * Trả về biểu tượng phù hợp dựa trên loại thông báo.
   */
  IconData _getIcon(String? type) {
    switch (type) {
      case 'lesson': return Icons.book;
      case 'streak': return Icons.flash_on;
      case 'badge': return Icons.emoji_events;
      default: return Icons.notifications;
    }
  }

  /**
   * Trả về màu sắc phù hợp dựa trên loại thông báo.
   */
  Color _getIconColor(String? type) {
    switch (type) {
      case 'lesson': return Colors.blue;
      case 'streak': return Colors.orange;
      case 'badge': return Colors.purple;
      default: return Colors.grey;
    }
  }

  /**
   * Định dạng thời gian từ Firestore Timestamp hoặc DateTime sang chuỗi dễ đọc.
   */
  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Vừa xong';
    try {
      DateTime date;
      if (timestamp is Timestamp) {
        date = timestamp.toDate();
      } else if (timestamp is DateTime) {
        date = timestamp;
      } else {
        return 'Vừa xong';
      }
      return "${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return 'Vừa xong';
    }
  }

  /**
   * Hiển thị hộp thoại chi tiết khi người dùng nhấn vào một thông báo.
   */
  void _showNotificationDetail(BuildContext context, Map<String, dynamic> notification) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getIconColor(notification['type']).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getIcon(notification['type']),
                      color: _getIconColor(notification['type']),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['type']?.toString().toUpperCase() ?? 'HỆ THỐNG',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _getIconColor(notification['type']),
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          notification['title'] ?? 'Thông báo',
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              Text(
                notification['message'] ?? 'Không có nội dung chi tiết.',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  color: AppTheme.textPrimary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(notification['timestamp']),
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Đã hiểu'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
