import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../models/essay_model.dart';
import '../../../themes/theme.dart';
import '../controllers/essay_controller.dart';
import 'EssayDetailView.dart';

/**
 * Giao diện Danh sách Bài luận (EssayListView).
 * Hiển thị danh sách các bài luận người dùng đã viết, được nhóm theo chủ đề (Topic).
 * Sử dụng StreamBuilder để cập nhật danh sách thời gian thực từ Firestore.
 */
class EssayListView extends StatelessWidget {
  EssayListView({super.key});

  final EssayController controller = Get.find<EssayController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Danh sách Bài luận',
          style: TextStyle(
              fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.color_appbar,
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: StreamBuilder<List<Essay>>(
          stream: controller.essaysStream,
          builder: (context, snapshot) {
            // Hiển thị vòng xoay tải dữ liệu
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // Xử lý trường hợp không có dữ liệu
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'Không có bài luận nào.',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              );
            }

            final essays = snapshot.data!;
            final essaysWithTopic = essays.where((essay) => essay.topic.isNotEmpty).toList();

            if (essaysWithTopic.isEmpty) {
              return const Center(
                child: Text(
                  'Không có bài luận với chủ đề.',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              );
            }

            // Lọc danh sách để chỉ hiển thị các chủ đề duy nhất trên thẻ (Card)
            final displayedTopics = <String>{};
            final uniqueEssays = essaysWithTopic.where((essay) {
              final isUnique = !displayedTopics.contains(essay.topic);
              if (isUnique) {
                displayedTopics.add(essay.topic);
              }
              return isUnique;
            }).toList();

            return ListView.builder(
              itemCount: uniqueEssays.length,
              itemBuilder: (context, index) {
                final essay = uniqueEssays[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: InkWell(
                    onTap: () {
                      // Khi nhấn vào, chuyển đến trang chi tiết chứa tất cả bài luận của chủ đề này
                      final topicEssays = essaysWithTopic
                          .where((e) => e.topic == essay.topic)
                          .toList();
                      Get.to(() => EssayDetailView(essays: topicEssays));
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tên chủ đề bài luận
                          Text(
                            essay.topic,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Tóm tắt nội dung bài luận (tối đa 100 ký tự)
                          Text(
                            essay.content.length > 100
                                ? '${essay.content.substring(0, 100)}...'
                                : essay.content,
                            style: const TextStyle(fontSize: 16, color: Colors.black87),
                          ),
                          const SizedBox(height: 12),
                          // Thông tin ngày tạo
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Ngày tạo: ${essay.createdAt}',
                                style: const TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
