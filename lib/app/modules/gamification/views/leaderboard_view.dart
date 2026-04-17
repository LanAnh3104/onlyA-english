import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/gamification_controller.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/modules/home/controllers/home_controller.dart';

/**
 * Giao diện Bảng Xếp Hạng (LeaderboardView).
 * Hiển thị thứ hạng của những người dùng có điểm số (XP) cao nhất:
 * - Phần Podium: Vinh danh Top 3 với hiệu ứng bục nhận giải (Vàng, Bạc, Đồng).
 * - Phần Danh sách: Liệt kê các người dùng từ hạng 4 trở xuống.
 * - Sticky Profile: Hiển thị thông tin thứ hạng cá nhân ở dưới cùng nếu người dùng không thuộc Top đầu.
 * - Sử dụng hiệu ứng Glassmorphism (BackdropFilter) để tạo cảm giác hiện đại.
 */
class LeaderboardView extends GetView<GamificationController> {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Hình nền lưới (Mesh Background) đa sắc độ
          _buildBackground(),
          
          // 2. Nội dung chính
          SafeArea(
            child: Obx(() {
              // Trạng thái đang tải dữ liệu
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              // Chia danh sách thành Top 3 và phần còn lại
              final top3 = controller.leaderboard.take(3).toList();
              final others = controller.leaderboard.skip(3).toList();

              return Column(
                children: [
                   _buildAppBar(), // Thanh tiêu đề tùy chỉnh
                   Expanded(
                     child: CustomScrollView(
                       physics: const BouncingScrollPhysics(),
                       slivers: [
                         // Khu vực bục vinh quang (Top 3)
                         SliverToBoxAdapter(
                           child: _buildPodium(top3),
                         ),
                         
                         // Danh sách bảng xếp hạng thông thường
                         SliverPadding(
                           padding: const EdgeInsets.symmetric(horizontal: 20),
                           sliver: SliverList(
                             delegate: SliverChildBuilderDelegate(
                               (context, index) {
                                 final user = others[index];
                                 return _buildLeaderboardTile(user, index);
                               },
                               childCount: others.length,
                             ),
                           ),
                         ),
                         // Khoảng trống để không bị đè bởi Sticky Profile
                         const SliverToBoxAdapter(child: SizedBox(height: 140)),
                       ],
                     ),
                   ),
                ],
              );
            }),
          ),
          
          // 3. Thanh thông tin cá nhân cố định ở dưới cùng
          _buildStickyProfile(),
        ],
      ),
    );
  }

  /**
   * Tạo nền Gradient chuyển màu kết hợp với các vòng tròn trang trí mờ.
   */
  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A), // Slate 900
            Color(0xFF1E1B4B), // Indigo 950
            Color(0xFF312E81), // Indigo 900
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -100, right: -100,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.blue.withOpacity(0.1)),
            ),
          ),
          Positioned(
            bottom: 100, left: -50,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.purple.withOpacity(0.1)),
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Thanh AppBar tùy chỉnh có nút quay lại và tiêu đề trung tâm.
   */
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              // Xử lý quay về Home nếu đang ở module khác
              if (Get.isRegistered<HomeController>()) {
                final homeController = Get.find<HomeController>();
                if (homeController.currentIndex.value != 0) {
                  homeController.backToHome();
                  return;
                }
              }
              Get.back();
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          ),
          const Spacer(),
          Text(
            'Bảng Xếp Hạng 🏆',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  /**
   * Xây dựng bục nhận giải cho Top 3 người dùng.
   * Thứ tự hiển thị: [Hạng 2] - [Hạng 1] - [Hạng 3]
   */
  Widget _buildPodium(List<Map<String, dynamic>> top3) {
    if (top3.isEmpty) return const SizedBox.shrink();
    
    // Sắp xếp lại danh sách để Hạng 1 nằm ở giữa
    List<Map<String, dynamic>> arranged = [];
    if (top3.length > 1) arranged.add(top3[1]);
    arranged.add(top3[0]);
    if (top3.length > 2) arranged.add(top3[2]);

    return Container(
      height: 400,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: arranged.map((user) {
          final bool isFirst = user['rank'] == 1;
          final bool isSecond = user['rank'] == 2;
          
          // Màu sắc tương ứng với thứ hạng
          final Color color = isFirst ? const Color(0xFFFFD700) : (isSecond ? const Color(0xFFE2E8F0) : const Color(0xFFCD7F32));
          // Độ cao bục khác nhau dựa trên hạng
          final double height = isFirst ? 180 : (isSecond ? 140 : 120);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildPodiumUser(user, color, isFirst), // Thông tin Avatar và tên
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: 90,
                      height: height,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color.withOpacity(0.3), color.withOpacity(0.05)],
                        ),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '#${user['rank']}',
                            style: GoogleFonts.outfit(
                              fontSize: isFirst ? 32 : 24,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${user['points']} XP',
                            style: GoogleFonts.outfit(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /**
   * Hiển thị Avatar và huy hiệu vương miện cho Top đầu.
   */
  Widget _buildPodiumUser(Map<String, dynamic> user, Color color, bool isFirst) {
    return Column(
      children: [
        if (isFirst)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Icon(Icons.workspace_premium, color: Color(0xFFFFD700), size: 28),
          ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.2), blurRadius: 10, spreadRadius: 2),
            ],
          ),
          child: CircleAvatar(
            radius: isFirst ? 35 : 28,
            backgroundColor: AppTheme.surface.withOpacity(0.1),
            child: Text(
              user['name'][0].toUpperCase(),
              style: GoogleFonts.outfit(
                fontSize: isFirst ? 28 : 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          user['name'].toString().split(' ').last, // Chỉ hiển thị tên ngắn
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: isFirst ? 16 : 14,
          ),
        ),
      ],
    );
  }

  /**
   * Tạo một hàng (Tile) trong danh sách bảng xếp hạng.
   */
  Widget _buildLeaderboardTile(Map<String, dynamic> user, int index) {
    bool isMe = user['isMe'] ?? false;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isMe ? Colors.white.withOpacity(0.15) : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isMe ? Colors.blue.withOpacity(0.5) : Colors.white.withOpacity(0.1),
                width: isMe ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Thứ hạng
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      '${user['rank']}',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Avatar
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 22,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF1E293B),
                    child: Text(
                      user['name'][0].toUpperCase(),
                      style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Tên người dùng
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                      ),
                      if (isMe)
                        Text(
                          'Thứ hạng của bạn',
                          style: GoogleFonts.outfit(fontSize: 12, color: Colors.blueAccent),
                        ),
                    ],
                  ),
                ),
                // Điểm XP
                Text(
                  '${user['points']} XP',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /**
   * Widget cố định ở đáy màn hình hiển thị Rank của chính người dùng.
   */
  Widget _buildStickyProfile() {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Obx(() {
        final me = controller.leaderboard.firstWhereOrNull((u) => u['isMe'] == true);
        if (me == null) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, const Color(0xFF0F172A).withOpacity(0.95)],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.blue.withOpacity(0.3), width: 1.5),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20)],
                ),
                child: Row(
                  children: [
                    Text(
                      '#${me['rank']}',
                      style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(width: 20),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: Text(
                        me['name'][0].toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Thứ hạng của bạn',
                        style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${me['points']} XP',
                      style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

