import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../themes/snackbar.dart';

/**
 * Điều khiển logic cho quá trình thanh toán (PaymentController).
 * Xử lý việc giao dịch để mở khóa các tính năng Premium hoặc khóa học:
 * - Mô phỏng quy trình xử lý thanh toán (Tích hợp PayOS/Stripe trong tương lai).
 * - Cập nhật trạng thái người dùng (Mở khóa VIP, tăng cấp độ).
 * - Gửi thông báo giao dịch thành công cho phía quản trị viên (Admin).
 */
class PaymentController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Các biến Rx theo dõi trạng thái giao dịch
  var isLoading = false.obs;
  var isPaymentSuccess = false.obs;

  /**
   * Thực hiện quy trình thanh toán cho một gói học hoặc nâng cấp Premium.
   * @param courseId Mã định danh của khóa học hoặc gói Premium (ví dụ: 'premium_membership').
   * @param amount Số tiền giao dịch.
   */
  Future<void> processPayment(String courseId, double amount) async {
    final user = _auth.currentUser;
    if (user == null) return;

    isLoading.value = true;
    
    try {
      // 1. Mô phỏng gọi API đến các cổng thanh toán (PayOS/Stripe/VNPay)
      // Trong thực tế, đây là lúc tạo link thanh toán hoặc mở Checkout webview.
      await Future.delayed(const Duration(seconds: 2));
      
      // 2. Mở khóa tính năng sau khi giả định thanh toán thành công
      // Trong ứng dụng thực, bước này sẽ được kích hoạt bởi Webhook từ cổng thanh toán.
      await _unlockCourse(user.uid, courseId);
      isPaymentSuccess.value = true;

      SnackBarCustom.GetSnackBarSuccess(
        title: 'Thanh toán thành công',
        content: 'Chúc mừng! Bạn đã mở khóa hội viên OnlyA Premium thành công.',
      );
    } catch (e) {
      SnackBarCustom.GetSnackBarError(
        title: 'Lỗi giao dịch',
        content: 'Đã xảy ra lỗi trong quá trình xử lý: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Phương thức nội bộ để cập nhật quyền lợi người dùng trong database.
   * - Thêm khóa học vào danh sách sở hữu.
   * - Kích hoạt trạng thái VIP.
   * - Gửi thông báo cho Admin để theo dõi dòng tiền/giao dịch.
   */
  Future<void> _unlockCourse(String uid, String courseId) async {
    final user = _auth.currentUser;
    
    // Cập nhật thông tin hội viên và lịch sử khóa học trong Firestore
    await _firestore.collection('users').doc(uid).update({
      'completedCourses': FieldValue.arrayUnion([courseId]), 
      'level': FieldValue.increment(1),
      'isVip': true, // Xác nhận người dùng đã là hội viên trả phí
    });

    // 3. Tạo thông báo cho hệ thống quản trị (Admin Dashboard)
    await _firestore.collection('admin_notifications').add({
      'title': 'Giao dịch Premium mới',
      'body': 'Người dùng ${user?.displayName ?? "Ẩn danh"} (${user?.email ?? "N/A"}) đã nâng cấp Premium thành công.',
      'type': 'payment',
      'item': courseId,
      'amount': courseId == 'premium_membership' ? '299.000 VNĐ' : 'Phí khóa học',
      'timestamp': FieldValue.serverTimestamp(),
      'userId': uid,
      'userEmail': user?.email,
      'isRead': false,
    });
  }
}
