import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/**
 * Controller quản lý Hệ thống Gamification (GamificationController).
 * Nhiệm vụ chính:
 * - Theo dõi và đồng bộ điểm số, chuỗi ngày học (streak), cấp độ và danh hiệu từ Firestore.
 * - Xây dựng và cập nhật bảng xếp hạng (Leaderboard) thời gian thực.
 * - Quản lý việc cộng điểm thưởng và mở khóa các thành tựu (Achievement).
 */
class GamificationController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Các thông số người dùng có thể quan sát (Rx) ---
  var userPoints = 0.obs;      // Tổng điểm tích lũy
  var userStreak = 0.obs;      // Chuỗi ngày học liên tục
  var userLevel = 1.obs;       // Cấp độ (Dựa trên điểm số: 100 điểm = 1 cấp)
  var userRank = 0.obs;        // Thứ hạng trong hệ thống
  var unlockedBadges = <String>[].obs; // Danh sách các huy hiệu/thành tựu đã đạt được
  var leaderboard = <Map<String, dynamic>>[].obs; // Danh sách Top 20 người dùng hàng đầu
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();      // Tải thông tin cá nhân
    loadLeaderboard();   // Tải bảng xếp hạng
  }

  /**
   * Đồng bộ dữ liệu người dùng từ Firestore theo thời gian thực.
   */
  void loadUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Lắng nghe sự thay đổi dữ liệu từ collection 'users'
    _firestore.collection('users').doc(user.uid).snapshots().listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        userPoints.value = data['points'] ?? 0;
        userStreak.value = data['streak'] ?? 0;
        
        // Công thức tính level: Mỗi 100 điểm tăng 1 cấp
        userLevel.value = (userPoints.value / 100).floor() + 1;
        unlockedBadges.value = List<String>.from(data['unlocked_badges'] ?? []);
        
        // Tự động cập nhật level lên Firestore nếu có sự thay đổi
        if (data['level'] != userLevel.value) {
           _firestore.collection('users').doc(user.uid).update({'level': userLevel.value});
        }
      }
    });
  }

  /**
   * Tải danh sách bảng xếp hạng từ Firestore.
   * Lấy Top 20 người dùng có điểm cao nhất.
   */
  void loadLeaderboard() async {
    isLoading.value = true;
    try {
      final query = await _firestore.collection('users')
          .orderBy('points', descending: true)
          .limit(20)
          .get();

      leaderboard.value = query.docs.map((doc) {
        final data = doc.data();
        return {
          'name': data['displayName'] ?? data['email'].split('@')[0],
          'points': data['points'] ?? 0,
          'uid': doc.id,
          'isMe': doc.id == _auth.currentUser?.uid,
        };
      }).toList();

      // Gán thứ hạng tương ứng (Rank)
      for (int i = 0; i < leaderboard.length; i++) {
        leaderboard[i]['rank'] = i + 1;
      }

      // Xử lý trường hợp người dùng hiện tại không nằm trong Top 20
      final me = leaderboard.firstWhereOrNull((u) => u['isMe'] == true);
      if (me == null && _auth.currentUser != null) {
        final myPoints = userPoints.value;
        // Đếm số lượng người có điểm cao hơn để xác định vị trí thực tế
        final countQuery = await _firestore.collection('users')
            .where('points', isGreaterThan: myPoints)
            .count()
            .get();
        
        final myRank = countQuery.count! + 1;
        // Thêm thông tin cá nhân vào danh sách hiển thị riêng
        leaderboard.add({
          'name': _auth.currentUser?.displayName ?? 'Bạn',
          'points': myPoints,
          'uid': _auth.currentUser?.uid,
          'isMe': true,
          'rank': myRank,
        });
      }
    } catch (e) {
      print("Error loading leaderboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Cộng điểm thưởng cho người dùng sau khi hoàn thành bài học/game.
   */
  void addPoints(int points) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'points': FieldValue.increment(points), // Sử dụng increment để tránh xung đột dữ liệu
      });
    }
    checkAchievements(); // Kiểm tra xem có đạt được thành tựu mới không
  }

  /**
   * Kiểm tra các mốc điểm để mở khóa huy hiệu (Achievement Logic).
   */
  void checkAchievements() {
    if (userPoints.value >= 100 && !unlockedBadges.contains('beginner')) {
      unlockAchievement('beginner', 'Người mới bắt đầu');
    }
    if (userPoints.value >= 1000 && !unlockedBadges.contains('persistent')) {
      unlockAchievement('persistent', 'Kiên trì');
    }
    if (userPoints.value >= 5000 && !unlockedBadges.contains('expert')) {
      unlockAchievement('expert', 'Chuyên gia English');
    }
  }

  /**
   * Thực hiện lưu thành tựu mới vào Firestore và hiển thị thông báo.
   */
  void unlockAchievement(String id, String name) async {
    unlockedBadges.add(id);
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'unlocked_badges': FieldValue.arrayUnion([id]),
      });
      // Hiển thị Snackbar chúc mừng
      Get.snackbar('Thành tựu mới!', 'Bạn đã mở khóa huy hiệu: $name',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF624E88),
          colorText: Colors.white);
    }
  }
}

