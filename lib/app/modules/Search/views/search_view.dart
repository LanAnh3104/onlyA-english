import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/search_controller.dart';
import 'widgets/search_item.dart';

/**
 * Giao diện màn hình Tìm kiếm (SearchView).
 * Hiển thị giao diện cho phép người dùng tìm kiếm từ điển Anh-Việt/Việt-Anh 
 * hoặc tìm kiếm các khóa học có sẵn trong hệ thống.
 */
class SearchView extends StatelessWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.put(HomeController());
    final SearchWordController controller = Get.find<SearchWordController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          // Làm mới dữ liệu từ Home và xóa danh sách kết quả cũ
          await homeController.refreshData();
          controller.results.clear();
        },
        child: CustomScrollView(
          slivers: [
            // 1. Header (Thanh đầu trang) chuyển động hiện đại
            SliverAppBar(
              expandedHeight: 220,
              backgroundColor: Colors.transparent,
              elevation: 0,
              pinned: true,
              leading: IconButton(
                onPressed: () => Get.back(),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  children: [
                    // Nền dải màu (Gradient)
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.primary.withOpacity(0.2), AppTheme.background],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    // Họa tiết trang trí hình tròn
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.accent.withOpacity(0.15),
                        ),
                      ),
                    ),
                    // Phần hiển thị lời chào và tên người dùng
                    Positioned(
                      left: 24,
                      bottom: 80,
                      child: Obx(() {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello,',
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            Text(
                              homeController.displayName.value.split(' ').first,
                              style: GoogleFonts.outfit(
                                fontSize: 32,
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Bảng điều khiển tìm kiếm (Search Panel)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Bộ chọn chế độ: Từ điển (Dictionary) hoặc Khóa học (Courses)
                      Row(
                        children: [
                          _buildModeChip(controller, 'dictionary', 'Dictionary'),
                          const SizedBox(width: 12),
                          _buildModeChip(controller, 'course', 'Courses'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Tùy chọn lọc nâng cao dựa trên chế độ đang chọn
                      Obx(() {
                        if (controller.searchMode.value == 'dictionary') {
                          // Nếu là từ điển: Chọn Anh-Việt hoặc Việt-Anh
                          return Row(
                            children: [
                              _buildLangButton(controller, 'AV', 'EN - VN'),
                              const SizedBox(width: 8),
                              _buildLangButton(controller, 'VA', 'VN - EN'),
                            ],
                          );
                        } else {
                          // Nếu là khóa học: Chọn cấp độ (All, A1, B1...)
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: ['All', 'A1', 'A2', 'B1', 'B2', 'C1'].map((lv) => Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: _buildLevelChip(controller, lv),
                              )).toList(),
                            ),
                          );
                        }
                      }),
                      const SizedBox(height: 16),
                      
                      // Ô nhập liệu tìm kiếm (Search TextField)
                      Column(
                        children: [
                          // Cảnh báo nếu dùng Web ở chế độ từ điển (SQLite offline ko chạy tốt trên Web)
                          if (kIsWeb && controller.searchMode.value == 'dictionary')
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.amber.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded, color: Colors.amber, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Tính năng Từ điển Offline được tối ưu cho thiết bị di động. Vui lòng sử dụng chế độ "Khóa học" trên Web.',
                                      style: GoogleFonts.outfit(color: Colors.amber, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          TextField(
                            style: GoogleFonts.outfit(color: AppTheme.textPrimary),
                            decoration: InputDecoration(
                              hintText: controller.searchMode.value == 'dictionary' 
                                  ? 'Tìm kiếm từ vựng...' 
                                  : 'Tìm bài học của bạn...',
                              prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primary),
                              contentPadding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onChanged: (query) => controller.search(query),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. Danh sách kết quả (Results List)
            Obx(() {
              final isDictionary = controller.searchMode.value == 'dictionary';
              final currentResults = isDictionary ? controller.results : controller.courseResults;

              // Hiển thị thông báo nếu không tìm thấy gì
              if (currentResults.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 64, color: AppTheme.textSecondary.withOpacity(0.3)),
                        const SizedBox(height: 16),
                        Text(
                          'No results found',
                          style: GoogleFonts.outfit(color: AppTheme.textSecondary, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Hiển thị danh sách kết quả (Từ vựng hoặc Khóa học)
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120), // Padding dưới để tránh bị đè bởi thanh điều hướng
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final entry = currentResults[index];
                      if (isDictionary) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SearchItem(entry: entry),
                        );
                      } else {
                        return _buildCourseCard(entry);
                      }
                    },
                    childCount: currentResults.length,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /**
   * Widget thành phần: Nút chọn chế độ tìm kiếm.
   */
  Widget _buildModeChip(SearchWordController controller, String mode, String label) {
    return Obx(() {
      final isSelected = controller.searchMode.value == mode;
      return Expanded(
        child: GestureDetector(
          onTap: () => controller.searchMode.value = mode,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primary : AppTheme.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: GoogleFonts.outfit(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    });
  }

  /**
   * Widget thành phần: Nút chọn ngôn ngữ (AV/VA).
   */
  Widget _buildLangButton(SearchWordController controller, String lang, String label) {
    return Obx(() {
      final isSelected = controller.selectedLanguage.value == lang;
      return GestureDetector(
        onTap: () => controller.changeLanguage(lang),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary.withOpacity(0.2) : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? AppTheme.primary : Colors.transparent),
          ),
          child: Text(
            label,
            style: GoogleFonts.outfit(
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      );
    });
  }

  /**
   * Widget thành phần: Chip chọn cấp độ khóa học.
   */
  Widget _buildLevelChip(SearchWordController controller, String lv) {
    return Obx(() {
      final isSelected = controller.selectedLevel.value == lv;
      return GestureDetector(
        onTap: () => controller.selectedLevel.value = lv,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary.withOpacity(0.2) : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            lv,
            style: GoogleFonts.outfit(
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      );
    });
  }

  /**
   * Widget thành phần: Card hiển thị thông tin bài học/khóa học được tìm thấy.
   */
  Widget _buildCourseCard(dynamic entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(12),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.book_rounded, color: AppTheme.primary),
        ),
        title: Text(
          entry['title'] ?? 'Course',
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            'Level: ${entry['level'] ?? 'N/A'}',
            style: GoogleFonts.outfit(color: AppTheme.textSecondary),
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.chevron_right_rounded, color: Colors.white),
        ),
        onTap: () => Get.toNamed(AppRoutes.LESSON_DETAIL, arguments: entry),
      ),
    );
  }
}

