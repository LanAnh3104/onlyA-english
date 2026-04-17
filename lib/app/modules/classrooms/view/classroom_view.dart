// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/modules/classrooms/view/widgets/item_column.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/modules/home/controllers/home_controller.dart';

/**
 * Giao diện Classroom (ClassroomView).
 * Đây là "trung tâm" điều hướng chính cho các hoạt động học tập.
 * Người dùng có thể chọn các kỹ năng cụ thể để luyện tập như Nghe, Đọc, Viết, Nói hoặc tham gia Games.
 */
class ClassroomView extends StatelessWidget {
  const ClassroomView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Phần tiêu đề (Header) ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary,
                      const Color(0xFF6366F1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nút Quay lại - Có xử lý logic quay về trang Home nếu đang ở trong Tab
                    InkWell(
                      onTap: () {
                        if (Get.isRegistered<HomeController>()) {
                          final homeController = Get.find<HomeController>();
                          if (homeController.currentIndex.value != 0) {
                            homeController.backToHome();
                            return;
                          }
                        }
                        Get.back();
                      },
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Classroom',
                            style: GoogleFonts.outfit(
                              fontSize: 28,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Choose the skill you want to practice today',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Lưới các mục kỹ năng (Grid) ──────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: 160,
                ),
                delegate: SliverChildListDelegate([
                  // Kỹ năng Nghe
                  ItemClassroom(
                    imagelink: 'assets/images/headphones.png',
                    content: 'Listening',
                    subtitle: 'Improve listening skills',
                    path: '/listening',
                    color: AppTheme.primary,
                  ),
                  // Kỹ năng Đọc
                  ItemClassroom(
                    imagelink: 'assets/images/read.png',
                    content: 'Reading',
                    subtitle: 'Reading comprehension',
                    path: '/reading',
                    color: AppTheme.accent,
                  ),
                  // Kỹ năng Viết
                  ItemClassroom(
                    imagelink: 'assets/images/write.png',
                    content: 'Writing',
                    subtitle: 'Essay & assignments',
                    path: '/essay',
                    color: AppTheme.success,
                  ),
                  // Kỹ năng Nói
                  ItemClassroom(
                    imagelink: 'assets/images/speak.png',
                    content: 'Speaking',
                    subtitle: 'Speaking & pronunciation',
                    path: '/courses',
                    color: Colors.purple,
                  ),
                  // Games giải trí & học tập
                  ItemClassroom(
                    imagelink: 'assets/images/game.jpg',
                    content: 'Games',
                    subtitle: 'Học qua Games',
                    path: '/game',
                    color: Colors.redAccent,
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
