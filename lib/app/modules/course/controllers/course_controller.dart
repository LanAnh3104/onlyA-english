// ignore_for_file: avoid_print, invalid_use_of_protected_member

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onlya_english/models/course.dart';
import 'package:onlya_english/models/speaking_topic%20.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../../models/lesson_noi.dart';

/**
 * Controller quản lý Khóa học và Luyện nói (CourseController).
 * Chịu trách nhiệm:
 * - Tải danh sách khóa học theo loại (Nghe, Nói, Đọc, Viết).
 * - Quản lý các bài học (Lessons) trong từng khóa học.
 * - Xử lý logic Luyện nói (Speaking): Từ vựng, Câu, Đoạn văn.
 * - Tích hợp Chuyển văn bản thành giọng nói (TTS) để phát âm mẫu.
 * - Quản lý phản hồi (Feedback) của học viên về bài học.
 */
class CourseController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterTts flutterTts = FlutterTts();

  // --- Danh sách Rx quản lý dữ liệu ---
  RxList<CourseModel> dbCourses = <CourseModel>[].obs;             // Khóa học từ Database
  RxList<LessonModel> lessons = <LessonModel>[].obs;               // Bài học trong khóa học hiện tại
  RxList<SpeakingTopicModel> speakingTopics = <SpeakingTopicModel>[].obs; // Các chủ đề luyện nói

  // Danh sách các loại khóa học mặc định hiển thị trên UI
  var courses = [
    {"title": "Nghe", "description": "Khóa học luyện nghe", "imageUrl": "assets/images/listen.png", "type": "nghe"},
    {"title": "Nói", "description": "Khóa học luyện nói", "imageUrl": "assets/images/talk.png", "type": "nói"},
    {"title": "Đọc", "description": "Khóa học luyện đọc", "imageUrl": "assets/images/read.png", "type": "đọc"},
    {"title": "Viết", "description": "Khóa học luyện viết", "imageUrl": "assets/images/write.png", "type": "viết"},
  ].obs;

  RxBool isLoading = false.obs;           // Trạng thái đang tải
  RxString selectedType = "nói".obs;      // Loại khóa học đang chọn

  // Dữ liệu chi tiết của chủ đề luyện nói đang thực hiện
  Rx<SpeakingTopicModel> speakingTopicData = SpeakingTopicModel(
    topicId: '', topicName: '', vocabulary: [], sentences: [], paragraph: '', imageUrl: '',
  ).obs;

  RxInt currentSpeakingPart = 1.obs;      // Phần luyện tập hiện tại (1: Từ, 2: Câu, 3: Đoạn văn)
  RxInt currentQuestionIndex = 0.obs;     // Chỉ số câu hỏi hiện tại trong phần

  // Kết quả nhận diện giọng nói và chấm điểm
  RxString recognizedText = "".obs;       // Văn bản AI nhận diện được từ giọng người dùng
  RxString incorrectWords = "".obs;       // Các từ phát âm sai
  RxDouble pronunciationScore = 0.0.obs;  // Điểm số phát âm (0-100)

  /**
   * Lấy danh sách khóa học từ Firestore dựa trên loại (Nghe/Nói/Đọc/Viết).
   */
  Future<void> getCoursesByType(String type) async {
    isLoading.value = true;
    selectedType.value = type;
    try {
      QuerySnapshot courseSnapshot = await _firestore
          .collection('courses')
          .where('type', isEqualTo: type)
          .get();
      dbCourses.value = courseSnapshot.docs
          .map((doc) => CourseModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print("Error fetching courses: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Lấy danh sách các bài học thuộc về một khóa học cụ thể.
   */
  Future<void> getLessonsByCourseId(String courseId) async {
    isLoading.value = true;
    try {
      QuerySnapshot lessonSnapshot = await _firestore
          .collection('lessons')
          .where('courseId', isEqualTo: courseId)
          .orderBy('order')
          .get();
      lessons.value = lessonSnapshot.docs
          .map((doc) => LessonModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print("Error fetching lessons: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Lấy toàn bộ danh sách chủ đề luyện nói (Speaking Topics) từ Firestore.
   */
  Future<void> getSpeakingTopics() async {
    isLoading.value = true;
    try {
      QuerySnapshot topicSnapshot =
          await _firestore.collection('speaking_topics').get();
      speakingTopics.value = topicSnapshot.docs
          .map((doc) => SpeakingTopicModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print("Error fetching speaking topics: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Tải dữ liệu chi tiết của một chủ đề luyện nói cụ thể để bắt đầu luyện tập.
   */
  Future<void> getSpeakingTopicData(String topicId) async {
    isLoading.value = true;
    try {
      DocumentSnapshot topicSnapshot =
          await _firestore.collection('speaking_topics').doc(topicId).get();
      if (topicSnapshot.exists) {
        speakingTopicData.value =
            SpeakingTopicModel.fromFirestore(topicSnapshot);
        currentSpeakingPart.value = 1; // Bắt đầu từ phần luyện từ (Part 1)
        currentQuestionIndex.value = 0; // Bắt đầu từ mục đầu tiên
        // Reset kết quả cũ
        recognizedText.value = "";
        incorrectWords.value = "";
        pronunciationScore.value = 0.0;
      }
    } catch (e) {
      print("Error fetching speaking topic data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /**
   * Sử dụng Text-to-Speech (TTS) để phát âm mẫu nội dung hiện tại (từ/câu/đoạn).
   */
  Future<void> speakCurrentSentence() async {
    String textToSpeak = "";

    // Xác định nội dung cần phát dựa trên phần luyện tập hiện tại
    if (currentSpeakingPart.value == 1) {
      textToSpeak = speakingTopicData.value.vocabulary[currentQuestionIndex.value];
    } else if (currentSpeakingPart.value == 2) {
      textToSpeak = speakingTopicData.value.sentences[currentQuestionIndex.value];
    } else if (currentSpeakingPart.value == 3) {
      textToSpeak = speakingTopicData.value.paragraph;
    }

    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5); // Tốc độ nói vừa phải để dễ nghe
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(textToSpeak);
  }

  /**
   * Chuyển sang mục luyện tập tiếp theo (từ kế tiếp, câu kế tiếp hoặc phần kế tiếp).
   */
  void nextQuestion() {
    if (currentSpeakingPart.value == 1) {
      if (currentQuestionIndex.value < speakingTopicData.value.vocabulary.length - 1) {
        currentQuestionIndex.value++;
      } else {
        // Hết từ vựng -> Chuyển sang luyện câu (Part 2)
        currentSpeakingPart.value = 2;
        currentQuestionIndex.value = 0;
      }
    } else if (currentSpeakingPart.value == 2) {
      if (currentQuestionIndex.value < speakingTopicData.value.sentences.length - 1) {
        currentQuestionIndex.value++;
      } else {
        // Hết câu -> Chuyển sang luyện đoạn văn (Part 3)
        currentSpeakingPart.value = 3;
        currentQuestionIndex.value = 0;
      }
    } else {
      // Kết thúc bài luyện -> Quay lại danh sách chủ đề
      Get.back();
    }
    // Reset kết quả nhận diện cho mục mới
    recognizedText.value = "";
    incorrectWords.value = "";
    pronunciationScore.value = 0.0;
  }

  /**
   * Quay lại mục luyện tập trước đó.
   */
  void previousQuestion() {
    if (currentQuestionIndex.value > 0) {
      currentQuestionIndex.value--;
    } else if (currentSpeakingPart.value > 1) {
      currentSpeakingPart.value--;
      // Quay lại mục cuối cùng của phần trước đó
      if (currentSpeakingPart.value == 1) {
        currentQuestionIndex.value = speakingTopicData.value.vocabulary.length - 1;
      } else if (currentSpeakingPart.value == 2) {
        currentQuestionIndex.value = speakingTopicData.value.sentences.length - 1;
      }
    } else {
      // Nếu đang ở mục 1 phần 1 -> Thoát ra ngoài
      Get.back();
    }
    recognizedText.value = "";
    incorrectWords.value = "";
    pronunciationScore.value = 0.0;
  }

  /**
   * Làm sạch dữ liệu khi rời khỏi trang chọn bài học.
   */
  void resetData() {
    selectedType.value = "";
    dbCourses.clear();
    lessons.clear();
  }

  @override
  void onInit() {
    super.onInit();
    getSpeakingTopics(); // Tải danh sách chủ đề ngay khi khởi tạo
  }

  // ==========================================
  // LOGIC PHẢN HỒI (FEEDBACK)
  // ==========================================
  
  RxList<Map<String, dynamic>> lessonFeedbacks = <Map<String, dynamic>>[].obs;

  /**
   * Gửi phản hồi/bình luận cho một bài học cụ thể.
   */
  Future<void> submitFeedback(String lessonId, String content) async {
    try {
      await _firestore.collection('lessons').doc(lessonId).collection('feedbacks').add({
        'userId': 'current_user_id', 
        'userName': 'Học viên OnlyA',
        'content': content,
        'timestamp': FieldValue.serverTimestamp(),
      });
      getFeedbacks(lessonId); // Tải lại danh sách phản hồi sau khi gửi
    } catch (e) {
      print("Error submitting feedback: $e");
    }
  }

  /**
   * Lấy danh sách phản hồi của học viên về bài học (stream thời gian thực).
   */
  void getFeedbacks(String lessonId) {
    _firestore
        .collection('lessons')
        .doc(lessonId)
        .collection('feedbacks')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      lessonFeedbacks.value = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }
}
