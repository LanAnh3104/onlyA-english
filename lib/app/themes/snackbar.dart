// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme.dart';

class SnackBarCustom {
  static void _showSystemSnackBar({
    required String title,
    required String content,
    required Color bgColor,
    required Widget titleIcon,
  }) {
    // Chạy sau khi frame hiện tại hoàn tất để đảm bảo có Overlay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Thêm một độ trễ ngắn để chắc chắn các dialog/bottomsheet khác đã đóng hoàn toàn
      Future.delayed(const Duration(milliseconds: 300), () {
        try {
          final context = Get.context;
          if (context == null) return;
          
          // Kiểm tra xem có Overlay không trước khi hiển thị
          if (Overlay.maybeOf(context) == null) {
            debugPrint('No overlay found, skipping snackbar');
            return;
          }
          
          Get.snackbar(
            title,
            content,
            titleText: Text(
              title,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            messageText: Text(
              content,
              style: GoogleFonts.outfit(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
              ),
            ),
            backgroundColor: bgColor.withOpacity(0.95),
            icon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: titleIcon,
            ),
            margin: const EdgeInsets.all(16),
            borderRadius: 20,
            duration: const Duration(seconds: 3),
            snackPosition: SnackPosition.TOP,
            barBlur: 20,
            boxShadows: [
              BoxShadow(
                color: bgColor.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          );
        } catch (e) {
          debugPrint('Snackbar Error: $e');
        }
      });
    });
  }

  static void GetSnackBarWarning(
      {required String title, required String content}) {
    _showSystemSnackBar(
      title: title,
      content: content,
      bgColor: AppTheme.warning,
      titleIcon: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
    );
  }

  static void GetSnackBarError(
      {required String title, required String content}) {
    _showSystemSnackBar(
      title: title,
      content: content,
      bgColor: AppTheme.error,
      titleIcon: const Icon(Icons.error_outline_rounded, color: Colors.white, size: 28),
    );
  }

  static void GetSnackBarSuccess(
      {required String title, required String content}) {
    _showSystemSnackBar(
      title: title,
      content: content,
      bgColor: AppTheme.success,
      titleIcon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 28),
    );
  }

  static void GetSnackBarInfo({
    required String title,
    required String content,
  }) {
    _showSystemSnackBar(
      title: title,
      content: content,
      bgColor: AppTheme.primary,
      titleIcon: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 28),
    );
  }
}

