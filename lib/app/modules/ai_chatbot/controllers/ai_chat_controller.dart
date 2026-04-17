import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:onlya_english/app/middleware/auth/controllers/auth_controller.dart';
import 'package:onlya_english/app/themes/snackbar.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

/**
 * Controller xử lý logic Trò chuyện với AI (AIChatController).
 * Chịu trách nhiệm:
 * - Gửi/nhận tin nhắn từ mô hình AI Groq (Llama-3).
 * - Lưu trữ và tải lịch sử trò chuyện từ Firebase Firestore.
 * - Xử lý tính năng Chuyển giọng nói thành văn bản (Speech to Text).
 * - Quản lý trạng thái đang nhập (typing) và cuộn tin nhắn.
 */
class AIChatController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthController _authController = Get.find<AuthController>();

  // --- Biến Rx quản lý trạng thái giao diện ---
  var messages = <Map<String, dynamic>>[].obs;      // Danh sách tin nhắn hiển thị
  var isTyping = false.obs;                         // Trạng thái AI đang suy nghĩ/trả lời
  var clearHistoryStatus = ''.obs;                  // Trạng thái xóa lịch sử (thành công/lỗi)
  final ScrollController scrollController = ScrollController(); // Điều khiển cuộn danh sách
  
  // Logic Chuyển giọng nói thành văn bản (Speech to Text)
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  var isListening = false.obs;                      // Đang lắng nghe giọng nói
  var speechEnabled = false.obs;                    // Thiết bị có hỗ trợ STT không
  String _lastWords = '';                           // Nội dung nhận diện được gần nhất
  
  // Cấu hình Groq AI (Sử dụng Llama-3 qua API Groq để phản hồi cực nhanh)
  final String _groqApiKey = ""; // TODO: Add your Groq API key here
  final String _groqModel = 'llama-3.3-70b-versatile'; 
  final List<Map<String, String>> _chatHistory = []; // Lưu ngữ cảnh trò chuyện tạm thời cho AI
  
  // Lời nhắc hệ thống (System Prompt) - Định hình tính cách cho AI
  final String _systemPrompt = 'Bạn là OnlyA Buddy, một giáo viên dạy tiếng Anh thân thiện và nhiệt huyết. '
      'Nhiệm vụ của bạn là giúp người dùng luyện tập tiếng Anh thông qua trò chuyện. '
      'Hãy trả lời ngắn gọn, khích lệ và sửa lỗi ngữ pháp nếu cần thiết.';

  /**
   * Gọi API Groq để nhận phản hồi từ mô hình AI.
   * Gửi toàn bộ ngữ cảnh trò chuyện (_chatHistory) để AI có thể hiểu được mạch hội thoại.
   */
  Future<String?> _callGroqApi(String userMessage) async {
    // Thêm tin nhắn của người dùng vào bộ nhớ đệm (context) của AI
    _chatHistory.add({'role': 'user', 'content': userMessage});

    try {
      final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

      // Tạo thân yêu cầu (Request body) với System Prompt dẫn dắt
      final messages = [
        {'role': 'system', 'content': _systemPrompt},
        ..._chatHistory,
      ];

      final body = jsonEncode({
        'model': _groqModel,
        'messages': messages,
        'max_tokens': 512,
        'temperature': 0.7,
      });

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_groqApiKey',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final text = data['choices']?[0]?['message']?['content'] as String?;
        if (text != null && text.isNotEmpty) {
          // Lưu phản hồi của AI vào lịch sử để duy trì context
          _chatHistory.add({'role': 'assistant', 'content': text});
          return text;
        }
      } else {
        // Xử lý các mã lỗi API (Quá tải, lỗi Key, v.v.)
        if (response.statusCode == 429) {
          return 'AI Buddy đang quá tải, vui lòng thử lại sau vài giây!';
        } else if (response.statusCode == 401) {
          return 'API Key không hợp lệ. Admin vui lòng kiểm tra lại.';
        }
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return 'Kết nối chậm, vui lòng thử lại!';
      }
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    _initSpeech();
    _fetchChatHistory();
    // Tự động cuộn xuống khi có tin nhắn mới
    ever(messages, (_) => _scrollToBottom());
  }

  void _initSpeech() async {
    try {
      speechEnabled.value = await _speechToText.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
          }
        },
        onError: (error) {
          isListening.value = false;
        },
      );
    } catch (e) {
      speechEnabled.value = false;
    }
  }

  void toggleListening() async {
    if (isListening.value) {
      await _speechToText.stop();
      isListening.value = false;
      if (_lastWords.isNotEmpty) {
        sendMessage(_lastWords);
        _lastWords = '';
      }
    } else {
      // Kiểm tra và yêu cầu quyền sử dụng Micro
      var status = await Permission.microphone.status;
      if (status.isDenied) {
        status = await Permission.microphone.request();
      }

      if (status.isGranted) {
        _lastWords = '';
        isListening.value = true;
        await _speechToText.listen(
          onResult: (result) {
            _lastWords = result.recognizedWords;
            if (result.finalResult) {
              isListening.value = false;
              sendMessage(_lastWords);
              _lastWords = '';
            }
          },
          localeId: 'en_US', // Ưu tiên nhận diện chuẩn tiếng Anh
        );
      } else {
        SnackBarCustom.GetSnackBarError(
          title: 'Quyên Truy Cập Micro', 
          content: 'Vui lòng cấp quyền micro để sử dụng tính năng này.'
        );
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /**
   * Tải lịch sử trò chuyện từ Firestore và hiển thị lên giao diện.
   */
  Future<void> _fetchChatHistory() async {
    final user = _auth.currentUser;
    if (user == null) return;

    isTyping.value = true;
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('ai_messages')
          .orderBy('timestamp', descending: false)
          .get();

      if (snapshot.docs.isNotEmpty) {
        messages.value = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'text': data['text'],
            'isAI': data['isAI'],
            'timestamp': (data['timestamp'] as Timestamp).toDate(),
          };
        }).toList();
      } else {
        // Nếu không có lịch sử cũ, hiển thị lời chào mặc định
        await _loadWelcomeMessage();
      }
    } catch (e) {
      await _loadWelcomeMessage();
    } finally {
      isTyping.value = false;
    }
  }

  Future<void> _loadWelcomeMessage() async {
    try {
      final doc = await _firestore.collection('system_settings').doc('ai_config').get();
      String welcome = 'Chào bạn! Mình là OnlyA Buddy. Rất vui được trò chuyện và luyện tiếng Anh cùng bạn. Hôm nay bạn thế nào?';
      if (doc.exists) {
        welcome = doc.data()?['welcome_message'] ?? welcome;
      }
      
      final msg = {
        'text': welcome,
        'isAI': true,
        'timestamp': DateTime.now(),
      };
      
      messages.add(msg);
      _saveToFirestore(msg); 
    } catch (e) {
      messages.add({
        'text': 'Chào bạn! Mình là OnlyA Buddy. Sẵn sàng học cùng bạn.',
        'isAI': true,
        'timestamp': DateTime.now(),
      });
    }
  }

  Future<void> _saveToFirestore(Map<String, dynamic> msg) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('ai_messages')
          .add({
        'text': msg['text'],
        'isAI': msg['isAI'],
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving AI message: $e');
    }
  }

  /**
   * Xóa toàn bộ lịch sử trò chuyện của người dùng hiện tại khỏi Firestore.
   */
  Future<void> clearChatHistory() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('ai_messages')
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      messages.clear();
      _loadWelcomeMessage();
      clearHistoryStatus.value = 'success'; 
    } catch (e) {
      clearHistoryStatus.value = 'error';
    }
  }

  /**
   * Gửi tin nhắn mới tới AI và xử lý nhận phản hồi.
   * Yêu cầu người dùng phải có trạng thái VIP hoặc Admin.
   */
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    
    // Kiểm tra quyền hạn (Chỉ VIP mới dùng được Chat AI)
    if (!_authController.isAdmin.value && !_authController.isVip.value) {
      SnackBarCustom.GetSnackBarError(
        title: 'Hội viên VIP', 
        content: 'Vui lòng nâng cấp VIP để trò chuyện cùng AI Buddy!'
      );
      return;
    }

    final userMsg = {
      'text': text,
      'isAI': false,
      'timestamp': DateTime.now(),
    };
    
    messages.add(userMsg);
    _saveToFirestore(userMsg); 

    isTyping.value = true;
    
    try {
      // Gửi lên Server Groq AI
      final aiText = await _callGroqApi(text);
      
      if (aiText != null) {
        final aiMsg = {
          'text': aiText,
          'isAI': true,
          'timestamp': DateTime.now(),
        };
        messages.add(aiMsg);
        _saveToFirestore(aiMsg);
      } else {
        // Nếu AI thất thất bại (lỗi mạng/token), dùng phản hồi giả lập để không ngắt quãng trải nghiệm
        final fallbackText = _generateMockResponse(text);
        final fallbackMsg = {
          'text': fallbackText,
          'isAI': true,
          'timestamp': DateTime.now(),
        };
        messages.add(fallbackMsg);
        _saveToFirestore(fallbackMsg);
      }
    } catch (e) {
      final errorMsg = {
        'text': 'Mình đang bận một chút, bạn thử lại sau ít phút nhé!',
        'isAI': true,
        'timestamp': DateTime.now(),
      };
      messages.add(errorMsg);
    } finally {
      isTyping.value = false;
    }
  }

  String _generateMockResponse(String userText) {
    userText = userText.toLowerCase();
    
    final Map<String, List<String>> responses = {
      'chào': [
        "Chào bạn! Rất vui được gặp bạn. Hôm nay bạn muốn luyện kỹ năng gì nào?",
        "Xin chào! Mình là OnlyA Buddy. Bạn đã sẵn sàng học tiếng Anh chưa?",
        "Hi there! How is your English learning quest going today?"
      ],
      'học': [
        "Học tập là một hành trình thú vị! Bạn muốn học từ vựng mới hay luyện phát âm?",
        "Tuyệt vời! Bạn có muốn mình gợi ý một chủ đề giao tiếp không?",
        "Learning is the eye of the mind. Bạn muốn bắt đầu với chủ đề gì?"
      ],
      'giúp': [
        "Mình luôn sẵn sàng! Bạn gặp khó khăn ở phần nào? Phát âm, ngữ pháp hay từ vựng?",
        "Đừng ngần ngại đặt câu hỏi nhé. Mình sẽ cố gắng giải thích giúp bạn.",
        "Sure! I'm here to help. What's on your mind?"
      ],
      'cảm ơn': [
        "Không có gì đâu! Chúc bạn học tốt nhé.",
        "Rất vui vì giúp được bạn! Keep up the good work!",
        "You're very welcome! Tiếp tục cố gắng nhé!"
      ],
      'english': [
        "English is the key to the world! Bạn thấy kỹ năng nào là khó nhất?",
        "Luyện tập hàng ngày là bí quyết thành công. Hãy thử nói 1 câu tiếng Anh cho mình nghe nào.",
        "I love English! Shall we practice some common phrases?"
      ]
    };

    for (var entry in responses.entries) {
      if (userText.contains(entry.key)) {
        return entry.value[DateTime.now().millisecond % entry.value.length];
      }
    }

    return "Mình nhận được tin nhắn của bạn rồi! Đó là một chủ đề thú vị. Bạn có thể chia sẻ thêm bằng tiếng Anh được khống? (That sounds interesting! Can you tell me more about that in English?)";
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}