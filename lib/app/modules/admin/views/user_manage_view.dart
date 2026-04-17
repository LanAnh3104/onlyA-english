import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../../../themes/theme.dart';

/**
 * Giao diện quản lý người dùng (AdminUserManageView).
 * Cho phép Admin:
 * - Xem danh sách thành viên.
 * - Khóa/Mở khóa tài khoản.
 * - Cấp/Hủy quyền VIP.
 */
class AdminUserManageView extends GetView<AdminController> {
  const AdminUserManageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // 1. Header biến thiên (SliverAppBar)
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF0F172A),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Quản lý Người dùng',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
                  ),
                ),
              ),
            ),
          ),

          // 2. Danh sách người dùng
          Obx(() {
            if (controller.isLoading.value && controller.allUsers.isEmpty) {
              return const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (controller.allUsers.isEmpty) {
              return SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: const Color(0xFF64748B)),
                      const SizedBox(height: 16),
                      Text('Chưa có người dùng nào', style: GoogleFonts.outfit(color: const Color(0xFF64748B))),
                    ],
                  ),
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final user = controller.allUsers[index];
                    return _buildUserCard(user);
                  },
                  childCount: controller.allUsers.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final String uid = user['id'] ?? '';
    final String name = user['displayName'] ?? user['email']?.split('@')[0] ?? 'Unknown';
    final String email = user['email'] ?? 'No Email';
    final bool isVip = user['isVip'] ?? false;
    final bool isBlocked = user['isBlocked'] ?? false;
    final int points = user['points'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        leading: CircleAvatar(
          backgroundColor: isVip ? Colors.amber.withOpacity(0.2) : Colors.blue.withOpacity(0.1),
          child: Icon(
            isVip ? Icons.workspace_premium : Icons.person,
            color: isVip ? Colors.amber : Colors.blue,
          ),
        ),
        title: Text(name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF1E293B))),
        subtitle: Text(email, style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
        trailing: isBlocked 
          ? const Icon(Icons.block_flipped, color: Colors.red, size: 20)
          : (isVip ? const Icon(Icons.star_rounded, color: Colors.amber, size: 20) : null),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              children: [
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoBadge('Points: $points', Colors.blue),
                    _buildInfoBadge(isVip ? 'VIP Member' : 'Standard', isVip ? Colors.amber : Colors.grey),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => controller.toggleVipStatus(uid, !isVip),
                        icon: Icon(isVip ? Icons.star_border : Icons.star, size: 18),
                        label: Text(isVip ? 'Gỡ VIP' : 'Cấp VIP', style: GoogleFonts.outfit()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.amber,
                          side: const BorderSide(color: Colors.amber),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => controller.toggleUserStatus(uid, !isBlocked),
                        icon: Icon(isBlocked ? Icons.lock_open : Icons.lock, size: 18),
                        label: Text(isBlocked ? 'Mở khóa' : 'Khóa', style: GoogleFonts.outfit()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isBlocked ? Colors.green : Colors.red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(
        text,
        style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}