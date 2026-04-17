import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:onlya_english/app/themes/snackbar.dart';

/**
 * Controller quản trị (AdminController).
 * Chịu trách nhiệm quản lý toàn bộ dữ liệu hệ thống bao gồm:
 * Người dùng, Flashcards, Các bài học (Nghe, Đọc, Nói), Phản hồi bài viết,
 * Thông báo hệ thống, Cấu hình AI và nạp dữ liệu mẫu.
 */
class AdminController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Các biến Rx quản lý trạng thái dữ liệu ---
  var totalUsers = 0.obs;           // Tổng số người dùng
  var totalLessons = 0.obs;         // Tổng số bài học (Flashcards)
  var allUsers = <Map<String, dynamic>>[].obs;              // Danh sách tất cả người dùng
  var adminFlashcards = <Map<String, dynamic>>[].obs;       // Danh sách Flashcards hệ thống
  var adminListeningLessons = <Map<String, dynamic>>[].obs; // Bài học kỹ năng Nghe
  var adminReadingLessons = <Map<String, dynamic>>[].obs;   // Bài học kỹ năng Đọc
  var adminSpeakingTopics = <Map<String, dynamic>>[].obs;   // Chủ đề luyện Nói
  var allUserEssays = <Map<String, dynamic>>[].obs;         // Bài viết luận của người dùng
  var adminCommunityPosts = <Map<String, dynamic>>[].obs;   // Các bài đăng cộng đồng
  var aiSystemPrompt = 'Chào bạn! Mình là OnlyA Buddy. Rất vui được trò chuyện và luyện tiếng Anh cùng bạn.'.obs; // Cấu hình lời chào của AI
  var adminNotifications = <Map<String, dynamic>>[].obs;    // Thông báo giao dịch/hệ thống cho Admin
  var userTransactions = <Map<String, dynamic>>[].obs;      // Lịch sử giao dịch của người dùng
  var isLoading = false.obs;         // Trạng thái đang tải dữ liệu

  // Cấu hình kết nối AI Groq
  final String _groqApiKey = ""; // TODO: Add your Groq API key here
  final String _groqModel = 'llama-3.3-70b-versatile';

  @override
  void onInit() {
    super.onInit();
    // Khởi tạo và nạp tất cả dữ liệu cần thiết cho Admin khi bắt đầu
    fetchStats();
    fetchUsers();
    fetchAdminFlashcards();
    fetchAdminListeningLessons();
    fetchAdminReadingLessons();
    fetchAdminSpeakingTopics();
    fetchUserEssays();
    fetchAdminCommunityPosts();
    fetchAISettings();
    listenToAdminNotifications();
  }

  /**
   * Lắng nghe các thông báo admin mới từ Firestore (Giao dịch thanh toán mới, v.v.).
   */
  void listenToAdminNotifications() {
    _firestore.collection('admin_notifications')
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docChanges.isNotEmpty) {
        for (var change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final data = change.doc.data();
            if (data != null && data['type'] == 'payment') {
              if (adminNotifications.isNotEmpty) {
                // Hiển thị thông báo nhanh khi có giao dịch mới
                SnackBarCustom.GetSnackBarSuccess(
                  title: 'Giao dịch mới!',
                  content: data['body'] ?? 'Có người dùng vừa thanh toán thành công.',
                );
              }
            }
          }
        }
      }
      adminNotifications.value = snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data()
      }).toList();
    });
  }

  /**
   * Lấy lịch sử giao dịch của một người dùng cụ thể.
   */
  void fetchUserTransactions(String uid) async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('admin_notifications')
          .where('userId', isEqualTo: uid)
          .where('type', isEqualTo: 'payment')
          .get();
      
      final txList = snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data()
      }).toList();

      txList.sort((a, b) {
        final t1 = a['timestamp'];
        final t2 = b['timestamp'];
        if (t1 == null || t2 == null) return 0;
        return (t2 as dynamic).compareTo(t1);
      });

      userTransactions.value = txList;
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Đánh dấu một thông báo admin là đã đọc.
   */
  Future<void> markNotificationAsRead(String id) async {
    await _firestore.collection('admin_notifications').doc(id).update({'isRead': true});
  }

  /**
   * Lấy số liệu thống kê tổng quát (Số user, số bài học).
   */
  void fetchStats() async {
    isLoading.value = true;
    try {
      final userDocs = await _firestore.collection('users').get();
      totalUsers.value = userDocs.size;
      final flashDocs = await _firestore.collection('flashcards').get();
      totalLessons.value = flashDocs.size;
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Lấy danh sách toàn bộ người dùng từ hệ thống.
   */
  void fetchUsers() async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('users').get();
      allUsers.value = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Chặn hoặc bỏ chặn người dùng.
   */
  Future<void> toggleUserStatus(String uid, bool isBlocked) async {
    await _firestore.collection('users').doc(uid).update({'isBlocked': isBlocked});
    fetchUsers();
  }

  // ==========================================
  // QUẢN LÝ FLASHCARDS (TỪ VỰNG)
  // ==========================================
  
  /**
   * Tải danh sách Flashcards hệ thống.
   */
  void fetchAdminFlashcards() async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('flashcards').get();
      adminFlashcards.value = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Thêm Flashcard mới vào cơ sở dữ liệu.
   */
  Future<void> addAdminFlashcard(String word, String type, String description, String pronounce) async {
    await _firestore.collection('flashcards').add({
      'word': word,
      'description': '$type: $description',
      'pronounce': pronounce,
    });
    fetchAdminFlashcards();
  }

  /**
   * Cập nhật thông tin Flashcard hiện có.
   */
  Future<void> updateAdminFlashcard(String id, String word, String type, String description, String pronounce) async {
    await _firestore.collection('flashcards').doc(id).update({
      'word': word,
      'description': '$type: $description',
      'pronounce': pronounce,
    });
    fetchAdminFlashcards();
  }

  /**
   * Xóa một Flashcard.
   */
  Future<void> deleteAdminFlashcard(String id) async {
    await _firestore.collection('flashcards').doc(id).delete();
    fetchAdminFlashcards();
  }

  // ==========================================
  // QUẢN LÝ BÀI HỌC NGHE (LISTENING)
  // ==========================================
  
  /**
   * Tải danh sách bài nghe hệ thống.
   */
  void fetchAdminListeningLessons() async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('lessons').get();
      adminListeningLessons.value = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Thêm bài học nghe mới (gồm nhiều phần: audio, transcript, questions).
   */
  Future<void> addAdminListeningLesson(String title, List<Map<String, dynamic>> sections) async {
    Map<String, dynamic> sectionMap = {};
    for (int i = 0; i < sections.length; i++) {
        sectionMap['section_${i+1}'] = sections[i];
    }
    await _firestore.collection('lessons').add({'title': title, 'sections': sectionMap});
    fetchAdminListeningLessons();
  }

  /**
   * Cập nhật bài học nghe.
   */
  Future<void> updateAdminListeningLesson(String id, String title, List<Map<String, dynamic>> sections) async {
    Map<String, dynamic> sectionMap = {};
    for (int i = 0; i < sections.length; i++) {
        sectionMap['section_${i+1}'] = sections[i];
    }
    await _firestore.collection('lessons').doc(id).update({'title': title, 'sections': sectionMap});
    fetchAdminListeningLessons();
  }

  /**
   * Xóa một bài học nghe.
   */
  Future<void> deleteAdminListeningLesson(String id) async {
    await _firestore.collection('lessons').doc(id).delete();
    fetchAdminListeningLessons();
  }

  // ==========================================
  // QUẢN LÝ BÀI HỌC ĐỌC (READING)
  // ==========================================
  
  /**
   * Tải danh sách bài đọc hệ thống.
   */
  void fetchAdminReadingLessons() async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('readings').get();
      adminReadingLessons.value = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Thêm bài đọc mới (Tiêu đề, cấp độ, nội dung, bộ câu hỏi).
   */
  Future<void> addAdminReadingLesson(Map<String, dynamic> data) async {
    await _firestore.collection('readings').add(data);
    fetchAdminReadingLessons();
  }

  /**
   * Cập nhật bài đọc.
   */
  Future<void> updateAdminReadingLesson(String id, Map<String, dynamic> data) async {
    await _firestore.collection('readings').doc(id).update(data);
    fetchAdminReadingLessons();
  }

  /**
   * Xóa một bài đọc.
   */
  Future<void> deleteAdminReadingLesson(String id) async {
    await _firestore.collection('readings').doc(id).delete();
    fetchAdminReadingLessons();
  }

  // ==========================================
  // QUẢN LÝ CHỦ ĐỀ NÓI (SPEAKING)
  // ==========================================
  
  /**
   * Tải danh sách các chủ đề luyện nói.
   */
  void fetchAdminSpeakingTopics() async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('speaking_topics').get();
      adminSpeakingTopics.value = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Thêm chủ đề nói mới.
   */
  Future<void> addSpeakingTopic(String name, String image, List<String> vocab, List<String> sentences, String para) async {
    await _firestore.collection('speaking_topics').add({
      'topicName': name,
      'imageUrl': image,
      'vocabulary': vocab,
      'sentences': sentences,
      'paragraph': para,
    });
    fetchAdminSpeakingTopics();
  }

  /**
   * Cập nhật chủ đề nói.
   */
  Future<void> updateSpeakingTopic(String id, String name, String image, List<String> vocab, List<String> sentences, String para) async {
    await _firestore.collection('speaking_topics').doc(id).update({
      'topicName': name,
      'imageUrl': image,
      'vocabulary': vocab,
      'sentences': sentences,
      'paragraph': para,
    });
    fetchAdminSpeakingTopics();
  }

  /**
   * Xóa một chủ đề nói.
   */
  Future<void> deleteSpeakingTopic(String id) async {
    await _firestore.collection('speaking_topics').doc(id).delete();
    fetchAdminSpeakingTopics();
  }

  // ==========================================
  // QUẢN LÝ BÀI VIẾT LUẬN (ESSAY)
  // ==========================================
  
  /**
   * Tải danh sách bài viết luận của tất cả người dùng để chấm điểm/phản hồi.
   */
  void fetchUserEssays() async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('essays').orderBy('createdAt', descending: true).get();
      allUserEssays.value = snapshot.docs.map((doc) {
        final data = doc.data();
        if (data['createdAt'] is Timestamp) {
          data['createdAt'] = (data['createdAt'] as Timestamp).toDate();
        }
        return {'id': doc.id, ...data};
      }).toList();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Cập nhật phản hồi (chấm điểm, nhận xét) cho một bài viết luận.
   */
  Future<void> updateEssayFeedback(String essayId, String feedbackText) async {
    await _firestore.collection('essays').doc(essayId).update({'feedback': feedbackText});
    fetchUserEssays();
    SnackBarCustom.GetSnackBarSuccess(title: 'Thành công', content: 'Đã cập nhật phản hồi bài viết!');
  }

  /**
   * Xóa một bài viết luận của người dùng.
   */
  Future<void> deleteUserEssay(String essayId) async {
    await _firestore.collection('essays').doc(essayId).delete();
    fetchUserEssays();
    SnackBarCustom.GetSnackBarSuccess(title: 'Thành công', content: 'Đã xóa bài viết!');
  }

  // ==========================================
  // QUẢN LÝ CỘNG ĐỒNG (COMMUNITY)
  // ==========================================
  
  /**
   * Tải danh sách các bài đăng trong diễn đàn.
   */
  void fetchAdminCommunityPosts() async {
    isLoading.value = true;
    try {
      final snapshot = await _firestore.collection('forum_posts').orderBy('timestamp', descending: true).get();
      adminCommunityPosts.value = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Xóa bài viết cộng đồng (nếu vi phạm quy tắc).
   */
  Future<void> deleteCommunityPost(String postId) async {
    await _firestore.collection('forum_posts').doc(postId).delete();
    fetchAdminCommunityPosts();
    SnackBarCustom.GetSnackBarSuccess(title: 'Thành công', content: 'Đã xóa bài viết vi phạm!');
  }

  /**
   * Phê duyệt hoặc hủy trạng thái VIP cho người dùng.
   */
  Future<void> toggleVipStatus(String uid, bool isVip) async {
    await _firestore.collection('users').doc(uid).update({'isVip': isVip});
    fetchUsers();
    SnackBarCustom.GetSnackBarSuccess(title: 'Cập nhật VIP', content: isVip ? 'Đã nâng cấp tài khoản lên VIP!' : 'Đã hủy quyền VIP.');
  }

  /**
   * Gửi thông báo hệ thống đến tất cả người dùng (Broadcast).
   */
  Future<void> sendBroadcastNotification(String title, String body) async {
    await _firestore.collection('broadcast_notifications').add({
      'title': title,
      'body': body,
      'message': body,
      'timestamp': FieldValue.serverTimestamp(),
      'type': 'announcement'
    });
    SnackBarCustom.GetSnackBarSuccess(title: 'Thông báo', content: 'Đã gửi thông báo hệ thống!');
  }

  // ==========================================
  // CẤU HÌNH AI & AUTO GENERATION
  // ==========================================

  /**
   * Tải cấu hình AI (Lời chào mừng).
   */
  void fetchAISettings() async {
    try {
      final doc = await _firestore.collection('system_settings').doc('ai_config').get();
      if (doc.exists) {
        aiSystemPrompt.value = doc.data()?['welcome_message'] ?? aiSystemPrompt.value;
      }
    } catch (e) {}
  }

  /**
   * Cập nhật tin nhắn chào mừng của hệ thống AI.
   */
  Future<void> updateAISystemSettings(String welcomeMessage) async {
    await _firestore.collection('system_settings').doc('ai_config').set({
      'welcome_message': welcomeMessage,
      'updatedAt': FieldValue.serverTimestamp()
    }, SetOptions(merge: true));
    aiSystemPrompt.value = welcomeMessage;
    SnackBarCustom.GetSnackBarSuccess(title: 'AI Config', content: 'Đã cập nhật cấu hình AI!');
  }

  // --- AI CONTENT GENERATION HELPER ---
  /**
   * Hàm gọi API Groq để tạo nội dung bài học bằng AI và trả về kết quả dạng JSON.
   */
  Future<dynamic> _callGroqForJSON(String prompt) async {
    try {
      final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_groqApiKey',
        },
        body: jsonEncode({
          'model': _groqModel,
          'messages': [
            {'role': 'system', 'content': 'You are a professional English curriculum creator. Return ONLY valid JSON. No markdown, no explanations.'},
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.8,
          'response_format': {'type': 'json_object'}
        }),
      ).timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        return jsonDecode(decodedBody)['choices'][0]['message']['content'];
      }
    } catch (e) {
      print('Groq API Error: $e');
    }
    return null;
  }

  /**
   * Nạp tự động 5 bài học Đọc (Reading) sử dụng AI.
   */
  Future<void> seedReadingLessons() async {
    isLoading.value = true;
    try {
      final readingAI = await _callGroqForJSON("""
        Generate 5 English reading lessons.
        Each lesson must be a JSON object with:
        - title: String (Vietnamese title)
        - level: String (Beginner, Intermediate, or Advanced)
        - content: String (English text, ~100 words)
        - translation: String (Vietnamese translation)
        - vocabulary: List of 3 objects {word, meaning, example}
        - questions: List of 5 objects {question, options: [3 items], answer: string_correct_option}
        Return a JSON object with a key "lessons" containing the list.
      """);

      if (readingAI != null) {
        final decoded = jsonDecode(readingAI);
        if (decoded['lessons'] != null) {
          for (var data in decoded['lessons']) {
            await _firestore.collection('readings').add(data);
          }
          SnackBarCustom.GetSnackBarSuccess(title: 'Thành công', content: 'Đã nạp 5 bài đọc mới bằng AI!');
          fetchAdminReadingLessons();
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Nạp tự động 5 chủ đề Nói (Speaking) sử dụng AI.
   */
  Future<void> seedSpeakingTopics() async {
    isLoading.value = true;
    try {
      final speakingAI = await _callGroqForJSON("""
        Generate 5 English speaking topics for practice.
        Each topic must be a JSON object with:
        - topicName: String (Vietnamese name)
        - imageUrl: "https://images.unsplash.com/photo-1518131359103-055278456248?w=800&q=80"
        - vocabulary: List of 5 words (strings)
        - sentences: List of 3 practice sentences (strings)
        - paragraph: String (A short reading paragraph about the topic)
        Return a JSON object with a key "topics" containing the list.
      """);

      if (speakingAI != null) {
        final decoded = jsonDecode(speakingAI);
        if (decoded['topics'] != null) {
          for (var data in decoded['topics']) {
            await _firestore.collection('speaking_topics').add(data);
          }
          SnackBarCustom.GetSnackBarSuccess(title: 'Thành công', content: 'Đã nạp 5 chủ đề Speaking mới!');
          fetchAdminSpeakingTopics();
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Nạp danh sách Flashcards mẫu vào hệ thống.
   */
  Future<void> seedFlashcards() async {
    isLoading.value = true;
    try {
      final flashcardData = [
        {'word': 'Adaptability', 'description': 'Noun: Khả năng thích nghi.', 'pronounce': '/əˌdæptəˈbɪlɪti/'},
        {'word': 'Collaboration', 'description': 'Noun: Sự cộng tác.', 'pronounce': '/kəˌlæbəˈreɪʃn/'},
        {'word': 'Discipline', 'description': 'Noun: Kỷ luật.', 'pronounce': '/ˈdɪsəplɪn/'},
        {'word': 'Innovation', 'description': 'Noun: Sự đổi mới.', 'pronounce': '/ˌɪnəˈveɪʃn/'},
        {'word': 'Perseverance', 'description': 'Noun: Sự kiên trì.', 'pronounce': '/ˌpɜːsəˈvɪərəns/'},
        {'word': 'Resilience', 'description': 'Noun: Khả năng phục hồi.', 'pronounce': '/rɪˈzɪliəns/'},
        {'word': 'Sustainability', 'description': 'Noun: Sự bền vững.', 'pronounce': '/səˌsteɪnəˈbɪlɪti/'},
        {'word': 'Commitment', 'description': 'Noun: Sự cam kết.', 'pronounce': '/kəˈmɪtmənt/'},
        {'word': 'Motivation', 'description': 'Noun: Động lực.', 'pronounce': '/ˌmôuvəˈvāSHən/'},
        {'word': 'Wisdom', 'description': 'Noun: Sự thông thái.', 'pronounce': '/ˈwizdəm/'},
      ];

      for (var data in flashcardData) {
        await _firestore.collection('flashcards').add({
          ...data,
          'userId': 'all',
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
      SnackBarCustom.GetSnackBarSuccess(title: 'Thành công', content: 'Đã nạp 10 Flashcards mẫu!');
      fetchAdminFlashcards();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> seedSpotifyLessons() async {
    isLoading.value = true;
    try {
      final spotifyLessons = [
        {
          'title': 'Lesson 4 - Music',
          'sections': {
            'section_1': {
              'title': 'Music Lesson',
              'audio': 'https://d3ctxlq1ktw2nl.cloudfront.net/staging/2021-3-6/4825b04a-0973-32b6-9278-c6841f0aebe9.mp3',
              'transcript': 'I think everyone loves music. Music is a great thing in life. Music makes people happy and relaxed. I really love music. I always listen to music when I have free time. I’m really excited when I find a good song. I keep repeating the song I love. I often go on music store and download my favorite songs. I cannot live without music. Music is a part of my life.',
              'Translation': 'Tôi nghĩ mọi người đều yêu âm nhạc. Âm nhạc là một điều tuyệt vời trong cuộc sống. Âm nhạc làm cho mọi người cảm thấy hạnh phúc và thư giãn. Tôi thực sự yêu âm nhạc. Tôi luôn nghe nhạc khi có thời gian rảnh. Tôi rất hào hứng khi tìm thấy một bài hát hay. Tôi cứ lặp đi lặp lại bài hát mình yêu thích. Tôi thường vào cửa hàng nhạc và tải về những bài hát yêu thích của mình. Tôi không thể sống thiếu âm nhạc. Âm nhạc là một phần cuộc sống của tôi.',
              'questions': [
                {'question': 'How does music make people feel?', 'answer': 'Happy and relaxed'},
                {'question': 'When does the speaker listen to music?', 'answer': 'When they have free time'},
                {'question': 'How do they react to finding a good song?', 'answer': 'Excited'},
                {'question': 'Where do they download songs from?', 'answer': 'Music store'},
                {'question': 'Can the speaker live without music?', 'answer': 'No'}
              ]
            }
          }
        },
        {
          'title': 'Lesson 5 - Cooking',
          'sections': {
            'section_1': {
              'title': 'Cooking Lesson',
              'audio': 'https://d3ctxlq1ktw2nl.cloudfront.net/staging/2021-3-6/ed9653cb-dfed-bc9b-9c5c-d1258b0d27e4.mp3',
              'transcript': 'Cindy loves cooking. She cooks almost every day. She is good at cooking. She goes to grocery store before she cooks. She buys a lot of vegetables, pork, and fish. She often keeps the food in the fridge. She makes very good pasta. Her husband thinks she is the best cook in the world. Cindy loves reading books about cooking. She wants to discover new recipes. She wants to be the best cook in the world.',
              'Translation': 'Cindy yêu thích nấu ăn. Cô ấy nấu ăn hầu như mỗi ngày. Cô ấy nấu ăn rất giỏi. Cô ấy đi chợ trước khi nấu. Cô ấy mua rất nhiều rau, thịt lợn và cá. Cô ấy thường cất thức ăn trong tủ lạnh. Cô ấy nấu món pasta rất ngon. Chồng cô ấy nghĩ cô ấy là người nấu ăn giỏi nhất thế giới. Cindy thích đọc sách về nấu ăn. Cô ấy muốn khám phá những công thức nấu ăn mới. Cô ấy muốn trở thành người nấu ăn giỏi nhất thế giới.',
              'questions': [
                {'question': 'How often does Cindy cook?', 'answer': 'Almost every day'},
                {'question': 'Where does she go before she cooks?', 'answer': 'Grocery store'},
                {'question': 'Name two things she buys.', 'answer': 'Vegetables, pork, or fish'},
                {'question': 'What dish does she make very well?', 'answer': 'Pasta'},
                {'question': 'What does her husband think of her?', 'answer': 'She is the best cook in the world'}
              ]
            }
          }
        },
        {
          'title': 'Topic E-mails',
          'sections': {
            'section_1': {
              'title': 'E-mails Topic',
              'audio': 'https://d3ctxlq1ktw2nl.cloudfront.net/staging/2021-3-6/440ffbc2-3289-5615-fc7b-024c079f5097.mp3',
              'transcript': 'Emails have become so popular nowadays. Almost everyone has email accounts. People use emails for different purposes. A lot of people need email to keep in touch with their friends and customers. It is difficult to sign up for something on the Internet without emails. People love emails because they are free, fast and effective. A person could have two or more emails. Do you have an email? If the answer is no, I think you should get one soon.',
              'Translation': 'Email đã trở nên rất phổ biến ngày nay. Hầu như mọi người đều có tài khoản email. Mọi người sử dụng email cho các mục đích khác nhau. Rất nhiều người cần email để giữ liên lạc với bạn bè và khách hàng của họ. Thật khó để đăng ký một thứ gì đó trên Internet mà không có email. Mọi người yêu thích email vì chúng miễn phí, nhanh chóng và hiệu quả. Một người có thể có hai hoặc nhiều email. Bạn có email không? Nếu câu trả lời là không, tôi nghĩ bạn nên có một cái sớm.',
              'questions': [
                {'question': 'Why do people use emails to keep in touch?', 'answer': 'Friends and customers'},
                {'question': 'Is it easy to sign up for things without an email?', 'answer': 'No'},
                {'question': 'Name three reasons why people love emails.', 'answer': 'Free, fast and effective'},
                {'question': 'How many email accounts can a person have?', 'answer': 'Two or more'},
                {'question': 'What does the speaker suggest if you don’t have an email?', 'answer': 'Get one soon'}
              ]
            }
          }
        },
        {
          'title': 'Topic Travelling',
          'sections': {
            'section_1': {
              'title': 'Travelling Topic',
              'audio': 'https://d3ctxlq1ktw2nl.cloudfront.net/staging/2021-3-6/a1fddcf0-ffa7-0d27-461f-410fddf5769c.mp3',
              'transcript': 'Travelling is a great thing in life. A lot of people love travelling. Travelling brings you amazing experiences. You can also learn a lot while travelling. You can learn about different countries and cultures. If you are interested in languages, travelling is a good way to improve your language skills. Also, you can make friends with different people when you travel. Before you travel, you should prepare carefully. You should think of your budget, places to visit, and maybe the language people speak.',
              'Translation': 'Du lịch là một điều tuyệt vời trong cuộc sống. Rất nhiều người yêu thích du lịch. Du lịch mang lại cho bạn những trải nghiệm tuyệt vời. Bạn cũng có thể học hỏi được nhiều điều khi đi du lịch. Bạn có thể tìm hiểu về các quốc gia và nền văn hóa khác nhau. Nếu bạn quan tâm đến ngôn ngữ, du lịch là một cách tốt để cải thiện kỹ năng ngôn ngữ của bạn. Ngoài ra, bạn có thể kết bạn với những người khác nhau khi đi du lịch. Trước khi đi du lịch, bạn nên chuẩn bị kỹ lưỡng. Bạn nên nghĩ về ngân sách, những nơi sẽ đến và có thể là ngôn ngữ mà người dân nói.',
              'questions': [
                {'question': 'What does traveling bring you?', 'answer': 'Amazing experiences'},
                {'question': 'What can you learn about while traveling?', 'answer': 'Countries and cultures'},
                {'question': 'How can traveling help with languages?', 'answer': 'Improve language skills'},
                {'question': 'What can you do with different people when you travel?', 'answer': 'Make friends'},
                {'question': 'Name one thing you should prepare before traveling.', 'answer': 'Budget, places to visit, or language'}
              ]
            }
          }
        },
      ];

      for (var lesson in spotifyLessons) {
        final existingIndex = adminListeningLessons.indexWhere((l) => l['title'] == lesson['title']);
        if (existingIndex != -1) {
          final id = adminListeningLessons[existingIndex]['id'];
          await _firestore.collection('lessons').doc(id).update({'sections': lesson['sections']});
        } else {
          await _firestore.collection('lessons').add(lesson);
        }
      }
      SnackBarCustom.GetSnackBarSuccess(title: 'Thành công', content: 'Đã nạp Spotify lessons!');
      fetchAdminListeningLessons();
    } finally {
      isLoading.value = false;
    }
  }
}
