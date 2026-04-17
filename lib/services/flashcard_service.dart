// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FlashcardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<bool> checkExistsWord(String word) async {
    try {
      // Lấy userId từ Firebase Authentication
      String? userId = _auth.currentUser?.uid;

      if (userId == null) {
        print("Không có người dùng đăng nhập!");
        return false;
      }

      // Kiểm tra sự tồn tại của từ trong Firestore
      final snapshot = await _db
          .collection('flashcards')
          .where('userId', isEqualTo: userId) // Lọc theo userId
          .where('word', isEqualTo: word.trim()) // Lọc theo từ
          .get();

      // Nếu có ít nhất một document, từ đã tồn tại
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print("Lỗi khi kiểm tra từ tồn tại: $e");
      return false;
    }
  }

  // Thêm flashcard vào Firestore
  Future<void> addFlashcard(
      String word, String description, String pronounce) async {
    try {
      if (await checkExistsWord(word)) {
        return;
      }
      // Lấy userId từ Firebase Authentication
      String? userId = _auth.currentUser?.uid;

      if (userId == null) {
        print("Không có người dùng đăng nhập!");
        return;
      }

      await _db.collection('flashcards').add({
        'word': word,
        'description': description,
        'pronounce': pronounce,
        'userId': userId, // Lưu userId vào flashcard
        'timestamp': FieldValue.serverTimestamp(),
      });
      print("Flashcard đã được lưu vào Firestore");
    } catch (e) {
      print("Lỗi khi lưu flashcard: $e");
    }
  }

  // Lấy flashcards của người dùng và global từ Firestore
  Future<List<Map<String, dynamic>>> getFlashcards() async {
    // Lấy userId từ Firebase Authentication
    String? userId = _auth.currentUser?.uid;

    // 1. Lấy flashcards cá nhân (của người dùng hiện tại)
    QuerySnapshot? personalSnapshot;
    if (userId != null) {
      personalSnapshot = await _db
          .collection('flashcards')
          .where('userId', isEqualTo: userId)
          .get();
    }

    // 2. Lấy flashcards "Global" (của hệ thống nạp sẵn)
    final globalSnapshot = await _db
        .collection('flashcards')
        .where('userId', isEqualTo: 'all') 
        .get();

    List<Map<String, dynamic>> allFlashcards = [];

    // Thêm từ cá nhân
    if (personalSnapshot != null) {
      allFlashcards.addAll(personalSnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'word': data['word'] ?? '',
          'description': data['description'] ?? '',
          'pronounce': data['pronounce'] ?? '',
          'timestamp': data.containsKey('timestamp') ? data['timestamp'] : null,
        };
      }));
    }

    // Thêm từ global
    allFlashcards.addAll(globalSnapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'word': data['word'] ?? '',
        'description': data['description'] ?? '',
        'pronounce': data['pronounce'] ?? '',
        'timestamp': data.containsKey('timestamp') ? data['timestamp'] : null,
      };
    }));

    // Sắp xếp theo word để dễ nhìn hoặc theo timestamp
    allFlashcards.sort((a, b) => (a['word'] as String).compareTo(b['word'] as String));

    return allFlashcards;
  }

  /// Xóa flashcard khỏi Firestore theo `id`
  Future<void> deleteFlashcard(String id) async {
    try {
      await _db.collection('flashcards').doc(id).delete();
      print("Flashcard đã được xóa: $id");
    } catch (e) {
      print("Lỗi khi xóa flashcard: $e");
    }
  }

  // Tìm flashcard theo id
  Future<Map<String, dynamic>?> findById(String id) async {
    try {
      // Lấy document theo ID
      final doc = await _db.collection('flashcards').doc(id).get();

      if (!doc.exists) {
        print("Flashcard không tồn tại: $id");
        return null;
      }

      // Trả về thông tin flashcard dưới dạng Map
      return {
        'id': doc.id,
        'word': doc['word'],
        'description': doc['description'],
        'pronounce': doc['pronounce'],
        'timestamp': doc['timestamp'],
      };
    } catch (e) {
      print("Lỗi khi tìm flashcard theo ID: $e");
      return null;
    }
  }

  Future<void> updateFlashcard(
      String id, String word, String description, String pronounce) async {
    try {
      // Lấy userId từ Firebase Authentication
      String? userId = _auth.currentUser?.uid;

      if (userId == null) {
        print("Không có người dùng đăng nhập!");
        return;
      }

      // Kiểm tra flashcard có tồn tại và thuộc về userId hay không
      final doc = await _db.collection('flashcards').doc(id).get();

      if (!doc.exists || doc.data()?['userId'] != userId) {
        print(
            "Flashcard không tồn tại hoặc không thuộc về người dùng hiện tại: $id");
        return;
      }

      // Cập nhật thông tin flashcard
      await _db.collection('flashcards').doc(id).update({
        'word': word,
        'description': description,
        'pronounce': pronounce,
      });

      print("Flashcard đã được cập nhật thành công.");
    } catch (e) {
      print("Lỗi khi cập nhật flashcard: $e");
    }
  }
}
