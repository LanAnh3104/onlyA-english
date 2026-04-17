import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:onlya_english/services/flashcard_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../services/database_service.dart';




/**
 * Controller xử lý tính năng tìm kiếm (Từ điển và Khóa học).
 * Quản lý trạng thái kết quả tìm kiếm, chế độ tìm kiếm và ngôn ngữ.
 */
class SearchWordController extends GetxController {
  // Biến lưu trữ kết quả tìm kiếm từ điển
  var results = <dynamic>[].obs;
  // Biến lưu trữ kết quả tìm kiếm khóa học
  var courseResults = <dynamic>[].obs;
  // Biến lưu trữ tất cả khóa học tải lên từ Firestore
  var allCourses = <dynamic>[].obs;
  // Biến trạng thái đang tải dữ liệu
  var isLoading = false.obs;
  // Ngôn ngữ tìm kiếm mặc định (Anh-Việt)
  var selectedLanguage = 'AV'.obs;
  // Chế độ tìm kiếm: 'dictionary' (từ điển) hoặc 'course' (khóa học)
  var searchMode = 'dictionary'.obs; 
  // Cấp độ khóa học được chọn để lọc
  var selectedLevel = 'All'.obs;

  final DatabaseService _databaseService = Get.put(DatabaseService());
  final FlashcardService _flashcardService = FlashcardService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    // Trên nền tảng Web, mặc định chuyển sang tìm kiếm khóa học
    if (kIsWeb) {
      searchMode.value = 'course';
    }
    loadAllCourses(); // Tải danh sách tất cả khóa học ngay khi khởi tạo
  }

  /**
   * Tải toàn bộ danh sách khóa học từ Firestore.
   */
  Future<void> loadAllCourses() async {
    try {
      if (allCourses.isEmpty) {
        isLoading.value = true;
        final snapshot = await _firestore.collection('courses').get();
        allCourses.value = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();
        courseResults.value = allCourses.toList(); // Hiển thị tất cả lúc bắt đầu
        isLoading.value = false;
        print("Đã tải ${allCourses.length} khóa học");
      }
    } catch (e) {
      print("Lỗi tải khóa học: $e");
      isLoading.value = false;
    }
  }

  /**
   * Hàm xử lý tìm kiếm chính dựa trên chế độ (Từ điển hoặc Khóa học).
   * @param query Từ khóa người dùng nhập vào.
   */
  void search(String query) async {
    try {
      if (searchMode.value == 'dictionary') {
        if (query.isEmpty) {
          results.clear();
          return;
        }
        if (selectedLanguage.value == 'AV') {
          results.value = await _databaseService.searchAV(query);
        } else {
          results.value = await _databaseService.searchVA(query);
        }
      } else {
        searchCourses(query);
      }
    } catch (e) {
      print("Search error: $e");
      results.clear();
    }
  }

  /**
   * Hàm lọc tìm kiếm khóa học dựa trên tiêu đề và cấp độ.
   * Tìm kiếm được thực hiện cục bộ trên tập dữ liệu allCourses đã tải.
   */
  void searchCourses(String query) async {
    try {
      // Tải lại khóa học nếu danh sách rỗng
      if (allCourses.isEmpty) {
        final snapshot = await _firestore.collection('courses').get();
        allCourses.value = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();
      }

      // Thực hiện lọc dữ liệu trong bộ nhớ
      var filtered = allCourses.toList();
      
      // Lọc theo query (tên khóa học)
      if (query.isNotEmpty) {
        filtered = filtered.where((c) => 
          (c['title'] ?? '').toString().toLowerCase().contains(query.toLowerCase())
        ).toList();
      }
      
      // Lọc theo cấp độ đã chọn
      if (selectedLevel.value != 'All') {
        filtered = filtered.where((c) => 
          (c['level'] ?? '') == selectedLevel.value
        ).toList();
      }

      courseResults.value = filtered;
    } catch (e) {
      print("Error searching courses: $e");
    }
  }

  /**
   * Thay đổi ngôn ngữ dịch (AV: Anh-Việt, VA: Việt-Anh).
   */
  void changeLanguage(String lang) {
    selectedLanguage.value = lang;
  }
}

