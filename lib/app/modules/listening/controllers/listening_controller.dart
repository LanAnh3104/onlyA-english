import 'package:get/get.dart';
import '../../../../services/listening_service.dart';
import '../../gamification/controllers/gamification_controller.dart';

/**
 * Controller quản lý Kỹ năng Nghe (ListeningController).
 * Chịu trách nhiệm:
 * - Tải danh sách các bài học nghe từ [ListeningService].
 * - Tìm kiếm và lọc các bài học theo tiêu đề.
 * - Quản lý trạng thái khi người dùng đang làm bài nghe (Câu hỏi hiện tại, điểm số).
 * - Tích hợp cộng điểm thông qua [GamificationController] khi trả lời đúng.
 */
class ListeningController extends GetxController {
  final ListeningService _service = ListeningService();
  
  // --- Danh sách bài học & Tìm kiếm ---
  var lessons = <Map<String, dynamic>>[].obs;     // Toàn bộ danh sách bài học
  var isLoading = false.obs;                      // Trạng thái đang tải
  var searchQuery = ''.obs;                       // Từ khóa tìm kiếm
  RxInt indexQuestion = 1.obs;                   // Chỉ số câu hỏi hiện tại

  /**
   * Trả về danh sách bài học đã được lọc theo từ khóa tìm kiếm [searchQuery].
   */
  List<Map<String, dynamic>> get filteredLessons {
    if (searchQuery.value.isEmpty) {
      return lessons.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return lessons
        .where((lesson) => 
            (lesson['title'] ?? '').toString().toLowerCase().contains(searchQuery.value.toLowerCase()))
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // --- Trạng thái buổi học chi tiết ---
  var selectedLesson = Rxn<Map<String, dynamic>>(); // Bài học đang được chọn
  var currentSectionIndex = 0.obs;                 // Phần (Section) hiện tại trong bài nghe
  var listeningScore = 0.obs;                      // Số câu trả lời đúng

  @override
  void onInit() {
    super.onInit();
    loadLessons(); // Tải dữ liệu khi khởi tạo
  }

  /**
   * Gọi service để lấy dữ liệu bài học từ kho lưu trữ.
   */
  void loadLessons() async {
    isLoading.value = true;
    try {
      lessons.value = await _service.getLessons();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Chuyển đến xem trước bài nghe đã chọn.
   */
  void selectLesson(Map<String, dynamic> lesson) {
    selectedLesson.value = lesson;
    currentSectionIndex.value = 0;
    listeningScore.value = 0;
    indexQuestion.value = 1;
    Get.toNamed('/listening-preview');
  }

  /**
   * Tăng điểm số khi trả lời đúng (được gọi từ View).
   */
  void incrementScore() {
    listeningScore.value++;
    final gamiController = Get.find<GamificationController>();
    gamiController.addPoints(10); // Cộng 10 điểm XP
  }

  /**
   * Chuyển sang phần tiếp theo hoặc kết thúc bài nghe (được gọi từ View).
   */
  void nextSection() {
    final sections = (selectedLesson.value?['sections'] as List?) ?? [];
    if (currentSectionIndex.value < sections.length - 1) {
      currentSectionIndex.value++;
      indexQuestion.value++;
    } else {
      Get.offNamed('/listening-summary');
    }
  }

  /**
   * (Legacy) Kiểm tra đáp án - Giữ lại để tránh lỗi tham chiếu nếu có.
   */
  void checkAnswer(int selectedOptionIndex, int correctOptionIndex) {
    if (selectedOptionIndex == correctOptionIndex) {
      incrementScore();
    } else {
      nextSection();
    }
  }
}