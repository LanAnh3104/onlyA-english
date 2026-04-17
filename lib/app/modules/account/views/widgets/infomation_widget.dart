import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/modules/account/controllers/account_controller.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';

class InfomationWidget extends StatelessWidget {
  const InfomationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountController controller = Get.find<AccountController>();
    
    return Obx(() {
      final user = controller.userInfo.value;
      final String displayName = user?.displayName ?? "English Learner";
      final int points = user?.points ?? 0;
      final int streak = user?.streak ?? 0;
      final int level = user?.level ?? 1;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Premium Avatar Section
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
                  ],
                ),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/unknown_avt.png',
                      fit: BoxFit.cover,
                      width: 120,
                      height: 120,
                      errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.person_rounded, size: 60, color: Colors.white),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.EDIT_INFOMATION),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
                      ],
                    ),
                    child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          Text(
            displayName,
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [const Shadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4)],
            ),
          ),
          Text(
            user?.email ?? "",
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          
          // Role Badge
          Obx(() {
            final isAdmin = Get.find<AuthController>().isAdmin.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isAdmin ? Colors.amber.withOpacity(0.2) : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isAdmin ? Colors.amber : Colors.white30,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                    color: isAdmin ? Colors.amber : Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isAdmin ? 'ADMINISTRATOR' : 'MEMBER',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isAdmin ? Colors.amber : Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            );
          }),
          
          const SizedBox(height: 16),
          
          // 2. Stats Dashboard (XP, Streak, Level)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildStatCard(
                  icon: Icons.auto_awesome_rounded,
                  label: 'XP Pts',
                  value: points.toString(),
                  color: const Color(0xFFFFD700), // Gold
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Streak',
                  value: '$streak Days',
                  color: const Color(0xFFFF5722), // Flame
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  icon: Icons.military_tech_rounded,
                  label: 'Level',
                  value: 'Lv. $level',
                  color: const Color(0xFF4ADE80), // Emerald
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
