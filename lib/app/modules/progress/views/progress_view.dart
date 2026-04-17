import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/progress_controller.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/**
 * Màn hình theo dõi tiến trình học tập (ProgressView).
 * Cung cấp cái nhìn tổng quan về thành tựu và lịch sử học tập của người dùng:
 * - Hiển thị biểu đồ vòng tròn cho tỷ lệ hoàn thành khóa học.
 * - Hiển thị thẻ chuỗi ngày học liên tiếp (Streak).
 * - Danh sách chi tiết các bài học đã hoàn thành.
 * - Danh sách lịch sử hoạt động gần đây với các biểu tượng phân loại (Listening, Reading...).
 */
class ProgressView extends GetView<ProgressController> {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Tiến độ học tập', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        backgroundColor: AppTheme.color_appbar,
        centerTitle: true,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary), onPressed: () => Get.back()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hôm nay bạn thế nào?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // 1. Thẻ tiến độ tổng quát (%)
            _buildOverallProgressCard(),
            const SizedBox(height: 20),
            
            // 2. Thẻ chuỗi ngày học (Streak)
            _buildStreakCard(),
            const SizedBox(height: 20),
            
            // 3. Danh sách các bài học đã chinh phục
            const Text('Các bài đã học', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildLearnedLessonsList(),
            const SizedBox(height: 20),
            
            // 4. Lịch sử hoạt động theo thời gian
            const Text('Lịch sử học tập gần đây', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildHistoryList(),
          ],
        ),
      ),
    );
  }

  /**
   * Widget hiển thị tỷ lệ hoàn thành bài học dưới dạng vòng tròn.
   */
  Widget _buildOverallProgressCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hoàn thành khóa học', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text('Giữ vững phong độ nhé!', style: TextStyle(color: Colors.blueGrey, fontSize: 13)),
            ],
          ),
          Obx(() => Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: controller.completionPercentage.value / 100,
                  strokeWidth: 8,
                  backgroundColor: Colors.white,
                  color: Colors.blue,
                ),
              ),
              Text(
                '${controller.completionPercentage.value.toStringAsFixed(0)}%',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
              ),
            ],
          )),
        ],
      ),
    );
  }

  /**
   * Widget hiển thị danh sách các bài học mà người dùng đã hoàn thành.
   */
  Widget _buildLearnedLessonsList() {
    return Obx(() {
      if (controller.learnedLessons.isEmpty) {
        return const Center(child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text('Bạn chưa hoàn thành bài học nào.'),
        ));
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.learnedLessons.length,
        itemBuilder: (context, index) {
          final lesson = controller.learnedLessons[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: Colors.green, size: 20),
              ),
              title: Text(lesson['lessonName'] ?? 'Bài học', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(lesson['courseName'] ?? 'Khóa học'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ),
          );
        },
      );
    });
  }

  /**
   * Widget hiển thị chuỗi ngày học tập liên tiếp (Streak).
   */
  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.flash_on, color: Colors.orange, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() => Text('${controller.learningStreak.value} Ngày học liên tiếp', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
              const SizedBox(height: 5),
              const Text('Học mỗi ngày để giữ streak!', style: TextStyle(color: Colors.blueGrey, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  /**
   * Widget hiển thị danh sách nhật ký học tập (Learning History).
   */
  Widget _buildHistoryList() {
    return Obx(() {
      if (controller.learningHistory.isEmpty) {
        return const Center(child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text('Bạn chưa có hoạt động nào hôm nay.'),
        ));
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.learningHistory.length,
        itemBuilder: (context, index) {
          final history = controller.learningHistory[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              leading: _getIconForActivity(history['activityType']),
              title: Text(history['activityType'] ?? 'Hoạt động'),
              subtitle: Text(history['details'] ?? ''),
              trailing: Text(
                history['timestamp'] != null 
                ? (history['timestamp'] as Timestamp).toDate().toString().substring(11, 16) 
                : 'Vừa xong'
              ),
            ),
          );
        },
      );
    });
  }

  /**
   * Trả về biểu tượng phù hợp cho từng loại hoạt động học tập.
   */
  Widget _getIconForActivity(String? type) {
    switch (type) {
      case 'Reading': return const Icon(Icons.book, color: Colors.green);
      case 'Listening': return const Icon(Icons.headphones, color: Colors.blue);
      case 'Flashcards': return const Icon(Icons.style, color: Colors.purple);
      case 'QuickTest': return const Icon(Icons.quiz, color: Colors.orange);
      default: return const Icon(Icons.timeline, color: Colors.grey);
    }
  }
}
