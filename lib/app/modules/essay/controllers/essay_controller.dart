import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../../models/essay_model.dart';
import '../../../../services/language_tool_service.dart';

/**
 * Controller quản lý module Viết luận (EssayController).
 * Chịu trách nhiệm:
 * - Theo dõi nội dung bài luận người dùng nhập.
 * - Gọi dịch vụ phân tích ngữ pháp và lỗi chính tả (LanguageToolService).
 * - Lưu trữ kết quả phân tích và nội dung bài luận vào Firestore.
 * - Cung cấp luồng dữ liệu (Stream) danh sách các bài luận đã viết của người dùng.
 */
class EssayController extends GetxController {
  final LanguageToolService _service = LanguageToolService();
  
  // --- Các biến quan sát (Rx) ---
  final essayText = ''.obs;        // Nội dung văn bản của bài luận
  final selectedTopic = 'General'.obs; // Chủ đề của bài luận
  final feedback = ''.obs;         // Kết quả phản hồi/phân tích từ AI/Công cụ
  final isLoading = false.obs;     // Trạng thái đang xử lý

  final _auth = FirebaseAuth.instance;

  /**
   * Lấy luồng dữ liệu danh sách các bài luận từ Firestore.
   */
  Stream<List<Essay>> get essaysStream => _service.getEssaysStream();

  /**
   * Phân tích nội dung bài luận hiện tại và lưu vào cơ sở dữ liệu.
   * Quy trình:
   * 1. Kiểm tra văn bản trống.
   * 2. Gọi API phân tích lỗi qua LanguageToolService.
   * 3. Lấy thông tin User hiện tại.
   * 4. Tạo đối tượng Essay và lưu vào Firestore.
   */
  Future<void> analyzeAndSaveEssay() async {
    if (essayText.isEmpty) return;

    isLoading.value = true;
    try {
      // 1. Phân tích lỗi ngữ pháp/chính tả
      final analysis = await _service.analyzeEssay(essayText.value);

      // 2. Xác thực người dùng
      String? userId = _auth.currentUser?.uid;
      if (userId == null) {
        feedback.value = 'Lỗi: Bạn chưa đăng nhập!';
        isLoading.value = false;
        return;
      }

      // 3. Khởi tạo đối tượng bài luận
      final essay = Essay(
        userId: userId,
        content: essayText.value,
        feedback: analysis,
        topic: selectedTopic.value,
        createdAt: DateTime.now(),
      );

      // 4. Lưu bài luận vào Firestore
      await _service.saveEssayToFirestore(essay);
      feedback.value = analysis;
    } catch (e) {
      feedback.value = 'Lỗi: Không thể phân tích bài luận lúc này.';
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Phân tích lỗi thời gian thực khi người dùng đang nhập văn bản.
   * Giúp người dùng thấy lỗi ngay lập tức mà không cần bấm Lưu.
   */
  Future<void> analyzeEssayOnChange(String text) async {
    feedback.value = ''; // Reset phản hồi cũ
    if (text.isEmpty) return;

    try {
      final analysis = await _service.analyzeEssay(text);
      feedback.value = analysis; // Hiển thị các lỗi tìm được
    } catch (e) {
      feedback.value = 'Lỗi: Không thể phân tích văn bản.';
    }
  }
}
