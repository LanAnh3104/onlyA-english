// ignore_for_file: prefer_interpolation_to_compose_strings, no_leading_underscores_for_local_identifiers

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../services/flashcard_service.dart';
import '../../../themes/snackbar.dart';
import '../../gamification/controllers/gamification_controller.dart';

/**
 * Controller quản lý Flashcard (FlashcardController).
 * Chịu trách nhiệm:
 * - Quản lý danh sách từ vựng cá nhân của người dùng.
 * - Thực hiện các thao tác CRUD (Thêm, Sửa, Xóa) từ vựng thông qua FlashcardService.
 * - Điều khiển luồng trò chơi trắc nghiệm (Quiz) dựa trên bộ từ vựng.
 * - Tương tác với GamificationController để cộng điểm khi người dùng trả lời đúng.
 */
class FlashcardController extends GetxController {
  final FlashcardService _flashcardService = FlashcardService();
  
  // --- Các biến quan sát (Rx) ---
  var flashcards = <Map<String, dynamic>>[].obs; // Danh sách các thẻ từ vựng
  var isLoading = false.obs;                      // Trạng thái đang tải dữ liệu
  final pageController = PageController();
  final currentIndex = 0.obs;

  // --- Logic cho trò chơi Quiz ---
  var quizIndex = 0.obs;         // Chỉ số câu hỏi hiện tại trong Quiz
  var quizScore = 0.obs;         // Điểm số hiện tại của Quiz
  var quizOptions = <String>[].obs; // Danh sách 4 lựa chọn cho câu hỏi hiện tại

  @override
  void onInit() {
    super.onInit();
    loadFlashcards(); // Tải danh sách từ vựng ngay khi khởi tạo
  }

  /**
   * Tải danh sách flashcard từ Firestore.
   */
  void loadFlashcards() async {
    isLoading.value = true;
    flashcards.value = await _flashcardService.getFlashcards();
    isLoading.value = false;
  }

  /**
   * Thêm một thẻ từ vựng mới (gọi trực tiếp service).
   */
  void addFlashcard(String word, String description, String pronounce) {
    _flashcardService.addFlashcard(word, description, pronounce);
  }

  /**
   * Thêm từ vựng mới có kiểm tra trùng lặp và hiển thị thông báo.
   */
  Future<void> addFlashcardbtn(
      String word, String description, String pronounce) async {
    if (await _flashcardService.checkExistsWord(word)) {
      SnackBarCustom.GetSnackBarWarning(
          title: 'Thông báo!', content: 'Từ đã tồn tại trong bộ sưu tập của bạn!');
      return;
    }
    _flashcardService.addFlashcard(word, description, pronounce);
  }

  /**
   * Xóa một thẻ từ vựng theo ID.
   */
  void deleteFlashcard(String id) {
    _flashcardService.deleteFlashcard(id);
    loadFlashcards(); // Làm mới danh sách sau khi xóa
    SnackBarCustom.GetSnackBarSuccess(
        title: 'Thành công', content: 'Đã xoá từ vựng khỏi bộ từ của bạn!');
  }

  /**
   * Cập nhật thông tin của một thẻ từ vựng hiện có.
   */
  void updateFlashcard(
      String id, String word, String description, String pronounce) {
    _flashcardService.updateFlashcard(id, word, description, pronounce);
  }

  /**
   * Hiển thị hộp thoại (Dialog) để người dùng nhập thông tin thêm từ mới.
   */
  void addword() {
    Get.defaultDialog(
      title: 'Thêm từ mới',
      content: Column(
        children: [
          TextField(
            decoration: const InputDecoration(hintText: 'Từ tiếng Anh'),
            onChanged: (value) => _newWord.value = value,
          ),
          TextField(
            decoration: const InputDecoration(hintText: 'Từ loại (n, v, adj...)'),
            onChanged: (value) => _newTypeOfWord.value = value,
          ),
          TextField(
            decoration: const InputDecoration(hintText: 'Nghĩa tiếng Việt'),
            onChanged: (value) => _newDescription.value = value,
          ),
          TextField(
            decoration: const InputDecoration(hintText: 'Phiên âm'),
            onChanged: (value) => _newPronunciation.value = value,
          ),
        ],
      ),
      textConfirm: 'Xác nhận',
      textCancel: 'Hủy',
      confirmTextColor: Colors.white,
      onConfirm: () {
        // Hiển thị loading khi đang lưu
        Get.dialog(
          const Center(child: CircularProgressIndicator()),
          barrierDismissible: false,
        );
        if (_newWord.value.isNotEmpty) {
          addFlashcardbtn(
            _newWord.value,
            '${_newTypeOfWord.value}: ${_newDescription.value.trim()}',
            _newPronunciation.value,
          );
          // Đợi dữ liệu được lưu rồi đóng dialog và tải lại danh sách
          Future.delayed(const Duration(seconds: 2), () {
            Get.back(); // Đóng loading
            Get.back(); // Đóng dialog nhập liệu
            loadFlashcards();
          });
        }
      },
    );
  }

  final _newWord = ''.obs;
  final _newDescription = ''.obs;
  final _newPronunciation = ''.obs;
  final _newTypeOfWord = ''.obs;

  /**
   * Hiển thị hộp thoại (Dialog) để chỉnh sửa một từ vựng đang có.
   */
  void updateWord(String id, String currentWord, String currentTypeOfWord,
      String currentDescription, String currentPronunciation) {
    
    TextEditingController _wordController = TextEditingController(text: currentWord);
    TextEditingController _typeOfWordController = TextEditingController(text: currentTypeOfWord);
    TextEditingController _descriptionController = TextEditingController(text: currentDescription);
    TextEditingController _pronunciationController = TextEditingController(text: currentPronunciation);

    Get.defaultDialog(
      title: 'Cập nhật từ',
      content: Column(
        children: [
          _buildEditField('Từ:', _wordController),
          _buildEditField('Từ loại:', _typeOfWordController),
          _buildEditField('Định nghĩa:', _descriptionController),
          _buildEditField('Phiên âm:', _pronunciationController),
        ],
      ),
      textConfirm: 'Cập nhật',
      textCancel: 'Hủy',
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.dialog(
          const Center(child: CircularProgressIndicator()),
          barrierDismissible: false,
        );
        if (_wordController.text.isNotEmpty) {
          updateFlashcard(
            id,
            _wordController.text,
            '${_typeOfWordController.text}: ${_descriptionController.text.trim()}',
            _pronunciationController.text,
          );
          Future.delayed(const Duration(seconds: 2), () {
            Get.back(); // Đóng loading
            Get.back(); // Đóng dialog cập nhật
            loadFlashcards();
          });
        }
      },
    );
  }

  /**
   * Hàm hỗ trợ xây dựng giao diện hàng nhập liệu trong Dialog.
   */
  Widget _buildEditField(String label, TextEditingController controller) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label)),
        Expanded(
          child: TextField(
            controller: controller,
            decoration: const InputDecoration(border: InputBorder.none),
          ),
        ),
      ],
    );
  }

  /**
   * Bắt đầu phiên làm bài trắc nghiệm (Quiz).
   */
  void startQuiz() {
    if (flashcards.isEmpty) return;
    quizIndex.value = 0;
    quizScore.value = 0;
    generateOptions(); // Tạo các lựa chọn cho câu hỏi đầu tiên
    Get.toNamed('/flashcard-quiz');
  }

  /**
   * Tạo 4 lựa chọn ngẫu nhiên cho câu hỏi Quiz (1 đúng, 3 sai).
   */
  void generateOptions() {
    if (flashcards.isEmpty) return;
    
    String correct = flashcards[quizIndex.value]['word'];
    List<String> options = [correct];
    
    // Lấy danh sách các từ khác để làm mồi nhử (distractors)
    List<Map<String, dynamic>> others = List.from(flashcards);
    others.removeAt(quizIndex.value);
    others.shuffle();
    
    for (var i = 0; i < 3 && i < others.length; i++) {
      options.add(others[i]['word']);
    }
    
    options.shuffle(); // Tráo đổi vị trí các đáp án
    quizOptions.value = options;
  }

  /**
   * Kiểm tra câu trả lời của người dùng.
   * Nếu đúng: Cộng điểm thưởng (Gamification).
   * Chuyển sang câu tiếp theo hoặc kết thúc Quiz.
   */
  void checkAnswer(String selected) {
    String correct = flashcards[quizIndex.value]['word'];
    if (selected == correct) {
      quizScore.value++;
      // Thống kê điểm thưởng vào hệ thống Gamification
      try {
        final gamiController = Get.find<GamificationController>();
        gamiController.addPoints(10); // Mỗi câu đúng được 10 điểm
      } catch (e) {
        print("Lỗi khi cộng điểm: $e");
      }
    }

    if (quizIndex.value < flashcards.length - 1) {
      quizIndex.value++;
      generateOptions(); // Chuẩn bị câu hỏi kế tiếp
    } else {
      // Hoàn thành bộ từ -> Chuyển sang màn hình tổng kết
      Get.offNamed('/flashcard-summary');
    }
  }

  /**
   * Đặt lại trạng thái Quiz về ban đầu.
   */
  void resetQuiz() {
    quizIndex.value = 0;
    quizScore.value = 0;
  }
}
