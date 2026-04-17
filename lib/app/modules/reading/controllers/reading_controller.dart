import 'package:get/get.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../../services/reading_service.dart';
import '../../gamification/controllers/gamification_controller.dart';

/**
 * Điều khiển logic cho kỹ năng Đọc (ReadingController).
 * Quản lý danh sách các bài tập đọc hiểu và quy trình làm bài:
 * - Tải dữ liệu từ [ReadingService].
 * - Hỗ trợ tìm kiếm và lọc danh sách bài đọc theo tên.
 * - Quản lý trạng thái bài đọc hiện tại và tính điểm.
 * - Tích hợp với [GamificationController] để cộng điểm thưởng sau khi hoàn thành.
 */
class ReadingController extends GetxController {
  final ReadingService _service = ReadingService();
  final FlutterTts _flutterTts = FlutterTts(); // Khởi tạo đối tượng TTS
  
  // Danh sách gốc các bài đọc
  var readings = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  // Từ khóa tìm kiếm
  var searchQuery = ''.obs;

  /**
   * Danh sách bài đọc đã được lọc dựa trên từ khóa tìm kiếm.
   */
  List<Map<String, dynamic>> get filteredReadings {
    if (searchQuery.value.isEmpty) {
      return readings.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return readings
        .where((reading) => 
            (reading['title'] ?? '').toString().toLowerCase().contains(searchQuery.value.toLowerCase()))
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // Thông tin bài đọc đang được chọn và điểm số đạt được
  var selectedReading = Rxn<Map<String, dynamic>>();
  var readingScore = 0.obs;

  @override
  void onInit(){
    super.onInit();
    loadReadings(); // Tự động tải dữ liệu khi khởi tạo
  }

  /**
   * Lấy danh sách các bài tập đọc từ tầng dịch vụ.
   */
  void loadReadings() async {
    isLoading.value = true;
    readings.value = await _service.getReadings();
    isLoading.value = false;
  }

  /**
   * Chọn một bài đọc cụ thể để bắt đầu luyện tập.
   * @param reading Map chứa thông tin chi tiết bài đọc.
   */
  void selectReading(Map<String, dynamic> reading) {
    selectedReading.value = reading;
    readingScore.value = 0;
    Get.toNamed('/reading-preview'); // Chuyển sang màn hình chuẩn bị
  }

  /**
   * Xử lý kết thúc bài đọc và cộng điểm thưởng.
   * @param score Số câu trả lời đúng.
   */
  void finishReading(int score) {
    readingScore.value = score;
    try {
      // Cộng điểm EXP thông qua GamificationController (mỗi câu đúng 15đ)
      final gamiController = Get.find<GamificationController>();
      gamiController.addPoints(score * 15);
    } catch (e) {
      print('Lỗi cộng điểm gamification trong Reading: $e');
    }
    Get.offNamed('/reading-summary'); // Chuyển sang màn hình kết quả
  }

  /**
   * Phát âm văn bản bằng công nghệ Text-to-Speech.
   * @param text Văn bản tiếng Anh cần phát âm.
   */
  Future<void> speak(String text) async {
    if (text.isEmpty) return;
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.speak(text);
  }

  @override
  void onClose() {
    _flutterTts.stop(); // Dừng phát âm khi controller bị hủy
    super.onClose();
  }
}