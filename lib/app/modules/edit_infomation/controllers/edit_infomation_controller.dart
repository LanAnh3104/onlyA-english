import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/snackbar.dart';

/**
 * Controller quản lý Chỉnh sửa Thông tin Cá nhân (EditInfomationController).
 * Chịu trách nhiệm:
 * - Tải thông tin người dùng hiện tại từ Firebase Auth và Firestore.
 * - Cập nhật các thông tin như: Họ tên, Ngày sinh, Giới tính.
 * - Đồng bộ hóa thông tin giữa Profile của Firebase Auth và tài liệu người dùng trong Firestore.
 * - Xử lý kiểm tra dữ liệu đầu vào (Validation).
 */
class EditInfomationController extends GetxController {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Các biến quan sát (Rx) lưu trữ thông tin tạm thời ---
  RxString displayName = ''.obs;    // Họ và tên hiển thị
  RxString dateOfBirth = ''.obs;   // Ngày sinh
  RxString sex = ''.obs;           // Giới tính
  RxString nameError = ''.obs;     // Thông báo lỗi kiểm tra tên

  @override
  void onInit() {
    super.onInit();
    loadUserInfo(); // Tải thông tin ngay khi controller được khởi tạo
  }

  /**
   * Tải thông tin chi tiết của người dùng từ Firebase và Firestore.
   */
  Future<void> loadUserInfo() async {
    try {
      final User? user = _firebaseAuth.currentUser;

      if (user != null) {
        await user.reload(); // Làm mới trạng thái user từ server
        final updatedUser = _firebaseAuth.currentUser;

        // Ưu tiên lấy tên từ Firebase Auth Profile
        displayName.value = updatedUser?.displayName ?? '';

        // Lấy thêm các thông tin mở rộng (ngày sinh, giới tính) từ Firestore
        final userDoc =
            await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          dateOfBirth.value = userDoc.data()?['dateOfBirth'] ?? '';
          sex.value = userDoc.data()?['sex'] ?? '';
        }
      }
    } catch (e) {
      print('Load User Info Error: $e');
      Get.snackbar(
        'Lỗi',
        'Không thể tải thông tin người dùng: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  /**
   * Cập nhật thông tin người dùng mới vào hệ thống.
   * @return true nếu cập nhật thành công, false nếu thất bại hoặc dữ liệu không hợp lệ.
   */
  Future<bool> updateUserInfo(
      String displayName, String dateOfBirth, String sex) async {
    
    // 1. Kiểm tra tính hợp lệ của dữ liệu (Validation)
    nameError.value = '';
    
    if (displayName.trim().isEmpty) {
      nameError.value = 'Họ và tên không được để trống';
      return false;
    }
    
    if (displayName.trim().length < 2) {
      nameError.value = 'Họ và tên quá ngắn';
      return false;
    }

    // Hiển thị vòng quay tải (Loading)
    Get.dialog(
      const Center(child: CircularProgressIndicator(color: Colors.white)),
      barrierDismissible: false,
    );

    try {
      final User? user = _firebaseAuth.currentUser;

      if (user != null) {
        // Cập nhật tên hiển thị trong Firebase Authentication
        await user.updateDisplayName(displayName);

        // Cập nhật thông tin chi tiết trong bộ sưu tập 'users' của Firestore
        final userDoc = _firestore.collection('users').doc(user.uid);
        await userDoc.set({
          'displayName': displayName,
          'dateOfBirth': dateOfBirth,
          'sex': sex,
        }, SetOptions(merge: true));

        // Cập nhật các biến Rx để giao diện phản hồi ngay lập tức
        this.displayName.value = displayName;
        this.dateOfBirth.value = dateOfBirth;
        this.sex.value = sex;

        SnackBarCustom.GetSnackBarSuccess(
            title: 'Thành Công', content: 'Cập nhật thông tin thành công');
        
        // Đóng loading dialog và quay lại màn hình trước đó
        Get.back(); // Đóng dialog
        Future.delayed(const Duration(milliseconds: 500), () => Get.back()); // Quay lại Profile
        return true;
      } else {
        Get.back(); // Đóng loading nếu user null
        return false;
      }
    } catch (e) {
      Get.back(); // Đóng loading khi gặp lỗi
      print('Update User Info Error: $e');
      SnackBarCustom.GetSnackBarError(
          title: 'Lỗi', content: 'Cập nhật thông tin thất bại. Vui lòng thử lại.');
      return false;
    }
  }
}
