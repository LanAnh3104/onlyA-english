import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/routes/app_routes.dart';
import 'package:onlya_english/app/themes/snackbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

/**
 * Điều khiển logic cho màn hình đăng nhập (LoginController).
 * Quản lý các phương thức xác thực và điều hướng người dùng:
 * - Hỗ trợ đăng nhập bằng tài khoản Google (OAuth2).
 * - Tự động điều hướng người dùng dựa trên vai trò (Admin/User) sau khi đăng nhập thành công.
 * - Quản lý việc lưu trữ trạng thái đăng nhập vào bộ nhớ cục bộ (SharedPreferences).
 */
class LoginController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Biến Rx theo dõi người dùng hiện tại
  final Rx<User?> user = Rx<User?>(null);
  final RxString dateOfBirth = ''.obs;
  final RxString sex = ''.obs;

  @override
  void onInit() {
    super.onInit();
    
    // Đăng ký lắng nghe sự thay đổi người dùng từ Google
    _googleSignIn.onCurrentUserChanged.listen((account) {
      user.value = account != null ? _auth.currentUser : null;
    });
    
    // Kiểm tra đăng nhập âm thầm (nếu người dùng đã đăng nhập trước đó)
    _googleSignIn.signInSilently();

    // TỰ ĐỘNG CHUYỂN TRANG KHI TRẠNG THÁI NGƯỜI DÙNG THAY ĐỔI
    ever(user, (User? u) async {
      if (u != null) {
        final authController = Get.find<AuthController>();
        // Kiểm tra quyền quản trị viên của người dùng
        await authController.checkAdminRole(u.uid);
        
        if (authController.isAdmin.value) {
          Get.offAllNamed(AppRoutes.ADMIN_DASHBOARD); // Chuyển đến bảng điều khiển Admin
        } else {
          Get.offAllNamed(AppRoutes.HOME); // Chuyển đến trang chủ người dùng
        }
      }
    });
  }

  /**
   * Thực hiện quy trình đăng nhập bằng Google.
   * - Hiển thị hộp thoại chọn tài khoản Google.
   * - Xác thực với Firebase bằng Credential từ Google.
   * - Kiểm tra và tạo hồ sơ người dùng trong Firestore nếu chưa có.
   */
  Future<void> signInWithGoogle() async {
    try {
      // Đảm bảo đăng xuất trước khi bắt đầu phiên đăng nhập mới
      await _googleSignIn.signOut();
      
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return; // Người dùng đã hủy bỏ thao tác chọn tài khoản
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Kiểm tra xem email này đã đăng ký trong hệ thống chưa
      final email = googleUser.email;
      final userDoc = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();

      if (userDoc.docs.isNotEmpty) {
        // Email đã tồn tại -> Chỉ cần đăng nhập
        final UserCredential userCredential = await _auth.signInWithCredential(credential);
        user.value = userCredential.user;

        setGoogleLogin(true); // Lưu trạng thái Google login
      } else {
        // Email mới -> Đăng ký hồ sơ người dùng mới
        final UserCredential userCredential = await _auth.signInWithCredential(credential);
        user.value = userCredential.user;

        if (user.value != null) {
          // Khởi tạo thông tin cơ bản trong Firestore
          await _firestore.collection('users').doc(user.value?.uid).set({
            'displayName': user.value?.displayName,
            'email': user.value?.email,
            'dateOfBirth': '01/01/0001',
            'sex': 'Khác',
            'role': 'user', // Mặc định là người dùng thường
          });
        }

        setGoogleLogin(true);
      }
    } catch (error) {
      SnackBarCustom.GetSnackBarError(
        title: 'Lỗi xác thực Google',
        content: 'Không thể truy cập bằng tài khoản Google: $error',
      );
    }
  }

  // Biến Rx lưu trạng thái đăng nhập Google
  var isGoogleLogin = false.obs;

  /**
   * Lưu hoặc xóa trạng thái đăng nhập bằng Google vào SharedPreferences.
   */
  void setGoogleLogin(bool isGoogle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isGoogleLogin', isGoogle);
    isGoogleLogin.value = isGoogle;
  }
}
