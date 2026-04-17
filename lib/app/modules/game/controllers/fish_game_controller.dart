import 'package:get/get.dart';
import 'dart:math';
import 'package:onlya_english/services/flashcard_service.dart';

/**
 * Controller điều khiển trò chơi Cá (FishGameController).
 * Đây là một trò chơi học tập từ vựng tương tác:
 * - Người chơi phải chọn đúng nghĩa của từ vựng để duy trì mức nước cho cá.
 * - Chọn đúng: Mức nước tăng lên.
 * - Chọn sai: Mức nước giảm xuống.
 * - Game Over: Khi mức nước cạn hoàn toàn (bằng 0).
 */
class FishGameController extends GetxController {
  final FlashcardService _flashcardService = FlashcardService();
  
  // --- Các biến trạng thái quan sát (Rx) ---
  RxList<Map<String, dynamic>> flashcards = <Map<String, dynamic>>[].obs; // Kho từ vựng lấy từ Flashcard
  RxInt currentWordIndex = 0.obs; // Chỉ số từ hiện tại đang hiển thị
  RxDouble waterLevel = 1.0.obs;  // Mức nước hiện tại (1.0 = đầy, 0.0 = cạn)
  RxBool isGameOver = false.obs;  // Trạng thái kết thúc trò chơi

  @override
  void onInit() {
    super.onInit();
    loadFlashcards(); // Tải dữ liệu từ vựng ngay khi vào game
  }

  /**
   * Tải danh sách flashcard từ cơ sở dữ liệu để làm câu hỏi.
   */
  Future<void> loadFlashcards() async {
    try {
      final List<Map<String, dynamic>> loadedFlashcards = await _flashcardService.getFlashcards();
      
      if (loadedFlashcards.isNotEmpty) {
        flashcards.value = loadedFlashcards;
        flashcards.shuffle(); // Xáo trộn vị trí các từ để tăng tính thử thách
      } else {
        print("Không có flashcard nào để chơi game.");
      }
    } catch (e) {
      print("Lỗi khi tải flashcards: $e");
    }
  }

  /**
   * Kiểm tra câu trả lời của người dùng.
   * @param isCorrect: true nếu người dùng chọn đúng nghĩa.
   */
  void checkAnswer(bool isCorrect) {
    if (flashcards.isEmpty) return;

    if (isCorrect) {
      // Tăng mức nước thêm 20% nếu đúng (tối đa là 1.0)
      waterLevel.value = (waterLevel.value + 0.2).clamp(0.0, 1.0);
    } else {
      // Giảm mức nước đi 20% nếu chọn sai
      waterLevel.value -= 0.2;
    }

    // Kiểm tra điều kiện thua cuộc
    if (waterLevel.value <= 0) {
      isGameOver.value = true;
    } else {
      // Chuyển sang từ tiếp theo (xoay vòng nếu hết danh sách)
      currentWordIndex.value = (currentWordIndex.value + 1) % flashcards.length;
    }
  }

  /**
   * Khởi động lại trò chơi.
   */
  void resetGame() {
    waterLevel.value = 1.0;
    isGameOver.value = false;
    currentWordIndex.value = 0;
    flashcards.shuffle();
  }

  /**
   * Lấy từ tiếng Anh hiện tại.
   */
  String get currentWord => flashcards.isNotEmpty
      ? flashcards[currentWordIndex.value]['word']
      : '';

  /**
   * Lấy nghĩa đúng của từ hiện tại.
   */
  String get correctMeaning => flashcards.isNotEmpty
      ? flashcards[currentWordIndex.value]['description']
      : '';

  /**
   * Tạo một nghĩa sai ngẫu nhiên để làm đáp án nhiễu.
   */
  String get randomFakeMeaning {
    if (flashcards.isEmpty) return '';
    final random = Random();
    final fakeWord = flashcards[random.nextInt(flashcards.length)]['description'];
    
    // Đảm bảo nghĩa sai không trùng với nghĩa đúng
    return fakeWord != correctMeaning ? fakeWord : randomFakeMeaning;
  }
}