import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../models/CustomUser.dart';
import '../../../themes/snackbar.dart';
import '../../../themes/theme.dart';

/**
 * Controller quản lý tất cả các tính năng liên quan đến tài khoản người dùng.
 * Bao gồm: Thông tin cá nhân, cài đặt giao diện (Dark Mode) và đổi mật khẩu.
 */
class AccountController extends GetxController {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Trạng thái người dùng hiện tại từ Firebase Auth
  Rx<User?> currentUser = Rx<User?>(null);
  // Thông tin chi tiết người dùng từ Firestore (Tên, ngày sinh, giới tính...)
  Rx<CustomUser?> userInfo = Rx<CustomUser?>(null); 

  // Trạng thái Chế độ tối (Dark Mode)
  RxBool isDarkMode = false.obs;
  // Trạng thái chờ khi thực hiện tác vụ (Loading)
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo(); // Tải thông tin người dùng ngay khi khởi tạo
    currentUser.bindStream(_firebaseAuth.authStateChanges()); // Lắng nghe thay đổi trạng thái đăng nhập
    _loadThemePreference(); // Tải cài đặt giao diện từ bộ nhớ tạm
  }

  /**
   * Tải tùy chọn Chế độ tối từ SharedPreferences.
   */
  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('isDarkMode') ?? false;
  }

  /**
   * Thay đổi Chế độ tối và lưu vào bộ nhớ tạm.
   * @param value true nếu bật Dark Mode, false nếu tắt.
   */
  Future<void> toggleDarkMode(bool value) async {
    isDarkMode.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  // Lấy tên hiển thị của người dùng từ Firebase
  String? get displayName => currentUser.value?.displayName;

  /**
   * Tải thông tin chi tiết người dùng từ bộ sưu tập 'users' trên Firestore.
   */
  Future<void> loadUserInfo() async {
    final User? currentUser = _firebaseAuth.currentUser;
    if (currentUser != null) {
      final docRef = _firestore.collection('users').doc(currentUser.uid);
      final snapshot = await docRef.get();

      if (snapshot.exists) {
        userInfo.value = CustomUser.fromMap(snapshot.data()!, currentUser.uid);
      }
    }
  }

  /**
   * Hàm nội bộ để tải thông tin người dùng và xử lý lỗi.
   */
  void _loadUserInfo() async {
    try {
      print("Đang tải thông tin người dùng...");
      final User? currentUser = _firebaseAuth.currentUser;

      if (currentUser == null) {
        print("Người dùng chưa đăng nhập!");
        return;
      }

      print("UID của người dùng: ${currentUser.uid}");
      final docRef = _firestore.collection('users').doc(currentUser.uid);
      final snapshot = await docRef.get();

      if (snapshot.exists) {
        print("Dữ liệu Firestore: ${snapshot.data()}");
        userInfo.value = CustomUser.fromMap(snapshot.data()!, currentUser.uid);
      } else {
        print("Không tìm thấy tài liệu cho uid: ${currentUser.uid}");
      }
    } catch (e) {
      print("Lỗi khi tải thông tin người dùng: $e");
    }
  }

  /**
   * Thực hiện đổi mật khẩu cho tài khoản.
   * Yêu cầu xác thực lại bằng mật khẩu hiện tại trước khi đổi.
   * @param currentPassword Mật khẩu cũ.
   * @param newPassword Mật khẩu mới.
   * @return true nếu thành công, false nếu thất bại.
   */
  Future<bool> changePassword(
      String currentPassword, String newPassword, String confirmPassword) async {
    // Reset lỗi
    currentPasswordError.value = '';
    newPasswordError.value = '';
    confirmPasswordError.value = '';

    // Validate nhanh
    if (currentPassword.isEmpty) {
      currentPasswordError.value = 'Vui lòng nhập mật khẩu hiện tại';
      return false;
    }
    if (newPassword.isEmpty) {
      newPasswordError.value = 'Vui lòng nhập mật khẩu mới';
      return false;
    }
    if (newPassword.length < 6) {
      newPasswordError.value = 'Mật khẩu phải có ít nhất 6 ký tự';
      return false;
    }
    if (newPassword != confirmPassword) {
      confirmPasswordError.value = 'Mật khẩu xác nhận không khớp';
      return false;
    }

    isLoading.value = true;
    try {
      final User? user = _firebaseAuth.currentUser;
      if (user == null) {
        throw Exception('Người dùng chưa đăng nhập');
      }

      // 1. Xác thực lại người dùng bằng mật khẩu hiện tại
      final AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);

      // 2. Cập nhật mật khẩu mới
      await user.updatePassword(newPassword);

      SnackBarCustom.GetSnackBarSuccess(
          title: 'Thành Công',
          content: 'Mật khẩu đã được thay đổi thành công !!');

      // Tự động quay lại sau khi thành công
      Future.delayed(const Duration(seconds: 1), () => Get.back());

      return true;
    } on FirebaseAuthException catch (e) {
      print('Change Password Error: $e');
      String errorMessage = 'Không thay đổi được mật khẩu';
      
      // Xử lý các lỗi cụ thể từ Firebase
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage = 'Mật khẩu hiện tại không chính xác';
        currentPasswordError.value = errorMessage;
      } else if (e.code == 'weak-password') {
        errorMessage = 'Mật khẩu mới quá yếu';
        newPasswordError.value = errorMessage;
      } else if (e.code == 'requires-recent-login') {
        errorMessage = 'Vui lòng đăng nhập lại để thực hiện thao tác này';
      }

      SnackBarCustom.GetSnackBarError(
          title: 'Lỗi', content: errorMessage);
      return false;
    } catch (e) {
      print('Change Password Error: $e');
      SnackBarCustom.GetSnackBarError(
          title: 'Lỗi', content: 'Có lỗi xảy ra, vui lòng thử lại sau');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Biến điều khiển hiển thị/ẩn mật khẩu cho các ô nhập liệu
  RxBool isPasswordVisible = false.obs;
  RxBool isCurrentPasswordVisible = false.obs;
  RxBool isConfirmPasswordVisible = false.obs;

  // Biến thông báo lỗi trên form
  RxString currentPasswordError = ''.obs;
  RxString newPasswordError = ''.obs;
  RxString confirmPasswordError = ''.obs;

  /**
   * Chuyển đổi trạng thái hiển thị mật khẩu mới.
   */
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  /**
   * Chuyển đổi trạng thái hiển thị mật khẩu hiện tại.
   */
  void toggleCurrentPasswordVisibility() {
    isCurrentPasswordVisible.value = !isCurrentPasswordVisible.value;
  }

  /**
   * Chuyển đổi trạng thái hiển thị mật khẩu xác nhận.
   */
  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }
}
