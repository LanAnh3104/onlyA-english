import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/course_controller.dart';
import '../../../components/states/empty_state.dart' as onlya_custom_states;
import '../../../components/states/loading_state.dart' as onlya_custom_states;

/**
 * Giao diện chính của module Khóa học/Speaking (CourseView).
 * Hiển thị danh sách các chủ đề Speaking (Speaking Topics) dưới dạng lưới (Grid).
 * Mỗi mục bao gồm hình ảnh minh họa và tên chủ đề.
 */
class CourseView extends GetView<CourseController> {
  const CourseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(
              controller.selectedType.value == ""
                  ? "Speaking"
                  : "Luyện ${controller.selectedType.value}",
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            )),
        centerTitle: true,
        leading: Obx(
          () => controller.selectedType.value == ""
              ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppTheme.textPrimary,
                    size: 20,
                  ),
                  onPressed: () => Get.back(),
                )
              : IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppTheme.textPrimary,
                    size: 20,
                  ),
                  onPressed: () {
                    controller.resetData();
                    Get.back();
                  },
                ),
        ),
        backgroundColor: AppTheme.color_appbar,
      ),
      body: _buildSpeakingTopicsList(),
    );
  }

  /**
   * Widget thành phần: Hiển thị danh sách các chủ đề Speaking.
   * Sử dụng GridView để hiển thị 2 cột chủ đề.
   * Trạng thái Loading và Empty được xử lý thông qua controller.
   */
  Widget _buildSpeakingTopicsList() {
    return Obx(() {
      // Hiển thị trạng thái đang tải
      if (controller.isLoading.value) {
        return onlya_custom_states.LoadingStateWidget(itemCount: 6);
      }
      
      // Hiển thị trạng thái trống nếu không có dữ liệu
      if (controller.speakingTopics.isEmpty) {
        return onlya_custom_states.EmptyStateWidget(
          title: 'Chưa có chủ đề',
          message: 'Hiện tại chưa có chủ đề Speaking nào được thêm vào hệ thống.',
          icon: Icons.speaker_notes_off,
          buttonText: 'Tải lại',
          onButtonPressed: () => controller.getSpeakingTopics(),
        );
      }

      return Padding(
        padding: EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.8,
          ),
          itemCount: controller.speakingTopics.length,
          itemBuilder: (context, index) {
            final speakingTopic = controller.speakingTopics[index];
            return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                bool isHovering = false;
                return InkWell(
                  onTap: () async {
                    // Tải dữ liệu chi tiết chủ đề trước khi chuyển sang màn hình luyện tập
                    await controller
                        .getSpeakingTopicData(speakingTopic.topicId);
                    Get.toNamed(AppRoutes.SPEAKING_PRACTICE);
                  },
                  onHover: (hovering) {
                    setState(() {
                      isHovering = hovering;
                    });
                  },
                  child: Card(
                    elevation: isHovering ? 8.0 : 4.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    color:
                        isHovering ? Colors.green[100] : Colors.lightGreen[50],
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Hình ảnh minh họa chủ đề
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.network(
                            speakingTopic.imageUrl,
                            height: 120.0,
                            width: 120.0,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.error,
                              size: 64,
                              color: Colors.red,
                            ),
                            loadingBuilder: (BuildContext context, Widget child,
                                ImageChunkEvent? loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 8.0),
                        // Tên chủ đề
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            speakingTopic.topicName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.blueGrey[800],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
    });
  }
}
