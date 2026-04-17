import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/**
 * Điều khiển logic cho việc theo dõi tiến độ học tập (ProgressController).
 * Quản lý các số liệu thống kê và lịch sử hoạt động của người dùng:
 * - Tính toán tỷ lệ hoàn thành các bài học dựa trên tổng số bài học.
 * - Theo dõi chuỗi ngày học tập (Learning Streak).
 * - Lấy lịch sử hoạt động và các bài học đã học từ Firestore.
 * - Ghi lại hoạt động mới vào nhật ký lịch sử của người dùng.
 */
class ProgressController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Các biến Rx để cập nhật giao diện tự động
  var completionPercentage = 0.0.obs; // Tỷ lệ hoàn thành %
  var learningStreak = 0.obs;           // Chuỗi ngày học liên tiếp
  var learningHistory = <Map<String, dynamic>>[].obs; // Lịch sử hoạt động gần đây
  var learnedLessons = <Map<String, dynamic>>[].obs;  // Danh sách bài học đã hoàn thành
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProgress();         // Lấy thống kê tổng quát
    fetchLearningHistory();  // Lấy lịch sử 10 hoạt động gần nhất
    fetchLearnedLessons();   // Lấy danh sách các bài đã học xong
  }

  /**
   * Truy xuất và tính toán tiến độ học tập tổng quát của người dùng.
   * - Lấy số lượng bài đã hoàn thành từ tài khoản.
   * - Lấy tổng số bài học có sẵn trong hệ thống để tính phần trăm.
   */
  Future<void> fetchProgress() async {
    final user = _auth.currentUser;
    if (user == null) return;

    isLoading.value = true;
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        learningStreak.value = data['streak'] ?? 0;
        
        // Tính toán phần trăm hoàn thành
        final completed = List<String>.from(data['completedCourses'] ?? []);
        final totalLessonsQuery = await _firestore.collection('lessons').get();
        final totalLessonsCount = totalLessonsQuery.docs.length;
        
        if (totalLessonsCount > 0) {
          completionPercentage.value = (completed.length / totalLessonsCount) * 100;
        } else {
          completionPercentage.value = 0.0;
        }
      }
    } catch (e) {
      print("Lỗi khi lấy tiến độ: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Lắng nghe lịch sử hoạt động học tập theo thời gian thực.
   * Giới hạn 10 mục hoạt động mới nhất được sắp xếp theo thời gian.
   */
  Future<void> fetchLearningHistory() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _firestore
        .collection('users')
        .doc(user.uid)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots()
        .listen((snapshot) {
      learningHistory.value = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  /**
   * Lắng nghe danh sách các bài học mà người dùng đã hoàn tất.
   */
  void fetchLearnedLessons() {
    final user = _auth.currentUser;
    if (user == null) return;

    _firestore
        .collection('users')
        .doc(user.uid)
        .collection('learned_lessons')
        .orderBy('dateLearned', descending: true)
        .snapshots()
        .listen((snapshot) {
      learnedLessons.value = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  /**
   * Ghi lại một hoạt động mới vào nhật ký của tài khoản.
   * @param activityType Loại hoạt động (ví dụ: 'quiz_completed', 'practice_finish').
   * @param details Chi tiết nội dung hoạt động.
   */
  Future<void> logActivity(String activityType, String details) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final historyItem = {
      'activityType': activityType,
      'details': details,
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('history')
        .add(historyItem);
    
    // Lưu ý: Listener trong fetchLearningHistory sẽ tự động cập nhật UI
  }
}
