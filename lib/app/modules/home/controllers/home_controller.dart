import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/services/recommendation_service.dart';
import 'package:onlya_english/models/speaking_topic .dart';

/**
 * Controller trung tâm của trang chủ (HomeController).
 * Chịu trách nhiệm:
 * - Theo dõi trạng thái đăng nhập của người dùng qua Firebase Auth.
 * - Quản lý điều hướng (Navigation Bar) qua [currentIndex].
 * - Gợi ý các chủ đề học tập dựa trên sở thích/tiến độ (Recommendation System).
 * - Cập nhật thông tin hiển thị cơ bản (Tên người dùng).
 */
class HomeController extends GetxController {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // --- Trạng thái Firebase Auth ---
  Rx<User?> currentUser = Rx<User?>(null);                // Thông tin user hiện tại
  RxString displayName = 'Người dùng'.obs;               // Tên hiển thị (Mặc định: 'User')

  // --- Điều hướng & Gợi ý ---
  RxInt currentIndex = 0.obs;                            // Tab đang được chọn ở Bottom Nav
  final RecommendationService _recommendationService = RecommendationService();
  var recommendedTopics = <SpeakingTopicModel>[].obs;   // Danh sách các bài học được gợi ý
  var isRecommendationsLoading = false.obs;            // Trạng thái tải gợi ý

  @override
  void onInit() {
    super.onInit();
    // Gắn luồng thay đổi trạng thái Auth vào biến [currentUser]
    currentUser.bindStream(_firebaseAuth.authStateChanges());
    
    // Theo dõi biến [currentUser] để cập nhật thông tin liên quan
    ever(currentUser, (user) {
      displayName.value = user?.displayName ?? 'Người dùng';
      if (user != null) {
        fetchRecommendations(); // Tải gợi ý bài học khi có user đăng nhập
      }
    });
  }

  /**
   * Tải danh sách bài học gợi ý cho người dùng từ [RecommendationService].
   */
  Future<void> fetchRecommendations() async {
    isRecommendationsLoading.value = true;
    try {
      recommendedTopics.value = await _recommendationService.getRecommendedTopics();
    } catch (e) {
      print("Lỗi khi tải gợi ý: $e");
    } finally {
      isRecommendationsLoading.value = false;
    }
  }

  // Tham chiếu đến AuthController để xử lý các tác vụ nâng cao nếu cần
  final AuthController authController = Get.find<AuthController>();

  /**
   * Làm mới dữ liệu trang chủ (Pull-to-refresh).
   */
  Future<void> refreshData() async {
    // Giả lập độ trễ khi làm mới dữ liệu
    await Future.delayed(const Duration(seconds: 1)); 
    await fetchRecommendations();
    update(); // Thông báo cập nhật cho các widget UI
  }

  /**
   * Phương thức tiện ích để quay về tab chính (Trang chủ).
   */
  void backToHome() {
    currentIndex.value = 0;
  }
}
