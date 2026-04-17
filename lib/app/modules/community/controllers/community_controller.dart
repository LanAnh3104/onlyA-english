import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/**
 * Controller xử lý logic Cộng đồng (CommunityController).
 * Quản lý các tính năng:
 * - Diễn đàn (Forum): Bài viết, bình luận.
 * - Trò chuyện (Chat): Nhắn tin trực tiếp giữa người dùng.
 * - Danh sách người dùng trong hệ thống.
 */
class CommunityController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Biến Rx quản lý trạng thái dữ liệu ---
  var forumPosts = <Map<String, dynamic>>[].obs;    // Danh sách bài viết trên diễn đàn
  var chatMessages = <Map<String, dynamic>>[].obs;  // Danh sách tin nhắn trong phòng chat hiện tại
  var isLoading = false.obs;                       // Trạng thái đang tải dữ liệu
  var users = <Map<String, dynamic>>[].obs;         // Danh sách người dùng khác để nhắn tin

  @override
  void onInit() {
    super.onInit();
    // Khởi tạo dữ liệu cộng đồng khi vào trang
    fetchForumPosts();
    fetchUsers();
  }

  /**
   * Lấy danh sách toàn bộ người dùng (trừ người dùng hiện tại) để kết nối trò chuyện.
   */
  void fetchUsers() {
    _firestore.collection('users').snapshots().listen((snapshot) {
      final currentUserId = _auth.currentUser?.uid;
      users.value = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .where((user) => user['id'] != currentUserId)
          .toList();
    });
  }

  /**
   * Tạo mã định danh phòng chat duy nhất giữa hai người dùng (dựa trên sắp xếp UID).
   */
  String getChatRoomId(String user1, String user2) {
    if (user1.compareTo(user2) > 0) {
      return "${user1}_$user2";
    } else {
      return "${user2}_$user1";
    }
  }

  // ==========================================
  // LOGIC DIỄN ĐÀN (FORUM)
  // ==========================================

  /**
   * Lắng nghe danh sách bài viết trên diễn đàn theo thời gian thực (mới nhất lên đầu).
   */
  void fetchForumPosts() {
    _firestore
        .collection('forum_posts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      forumPosts.value = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  /**
   * Tạo bài viết mới trên diễn đàn.
   */
  Future<void> createPost(String title, String content, String category) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('forum_posts').add({
      'title': title,
      'content': content,
      'category': category, // Ví dụ: 'Hỏi đáp', 'Thảo luận'
      'authorId': user.uid,
      'authorName': user.displayName ?? 'Ẩn danh',
      'authorEmail': user.email,
      'timestamp': FieldValue.serverTimestamp(),
      'likes': 0,
      'commentsCount': 0,
    });
  }

  /**
   * Thêm bình luận vào một bài viết cụ thể.
   */
  Future<void> addComment(String postId, String text) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('forum_posts')
        .doc(postId)
        .collection('comments')
        .add({
      'text': text,
      'authorId': user.uid,
      'authorName': user.displayName ?? 'Ẩn danh',
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Tăng số lượng bình luận của bài viết
    await _firestore.collection('forum_posts').doc(postId).update({
      'commentsCount': FieldValue.increment(1),
    });
  }

  // ==========================================
  // LOGIC TRÒ CHUYỆN (CHAT)
  // ==========================================

  /**
   * Lắng nghe tin nhắn trong một phòng chat cụ thể.
   */
  void listenToMessages(String chatRoomId) {
    _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      chatMessages.value = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  /**
   * Gửi tin nhắn tới một người dùng khác.
   */
  Future<void> sendMessage(String chatRoomId, String message) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .add({
      'text': message,
      'senderId': user.uid,
      'senderName': user.displayName ?? 'Ẩn danh',
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Cập nhật tin nhắn cuối cùng để hiển thị ở danh sách phòng chat
    await _firestore.collection('chat_rooms').doc(chatRoomId).set({
      'lastMessage': message,
      'lastTimestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
