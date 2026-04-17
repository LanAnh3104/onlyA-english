import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý Cộng đồng (AdminCommunityManageView).
 */
class AdminCommunityManageView extends GetView<AdminController> {
  const AdminCommunityManageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF0F172A),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Điều phối Cộng đồng',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF4F46E5)],
                  ),
                ),
              ),
            ),
          ),

          Obx(() {
            if (controller.isLoading.value && controller.adminCommunityPosts.isEmpty) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final post = controller.adminCommunityPosts[index];
                    return _buildPostCard(post);
                  },
                  childCount: controller.adminCommunityPosts.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Colors.indigo.withOpacity(0.1),
          child: const Icon(Icons.forum, color: Colors.indigo),
        ),
        title: Text(post['title'] ?? 'Post Content', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        subtitle: Text('Author: ${post['authorName'] ?? 'Anonymous'}', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
        trailing: IconButton(
          icon: const Icon(Icons.delete_sweep_rounded, color: Colors.red),
          onPressed: () => controller.deleteCommunityPost(post['id']),
        ),
      ),
    );
  }
}