// ignore_for_file: unused_import, avoid_print, use_super_parameters, unused_field

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onlya_english/app/modules/course/controllers/course_controller.dart';
import 'package:onlya_english/app/themes/snackbar.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:dart_levenshtein/dart_levenshtein.dart';

/**
 * Giao diện Luyện nói chi tiết (SpeakingPracticeView).
 * Đây là nơi người dùng thực hiện các bài tập phát âm.
 * Quy trình luyện tập gồm 3 phần:
 * 1. Luyện phát âm từng từ vựng (Vocabulary).
 * 2. Luyện phát âm từng câu (Sentences).
 * 3. Luyện đọc một đoạn văn (Paragraph).
 * 
 * Tính năng chính:
 * - Nhận diện giọng nói thời gian thực (Speech to Text).
 * - Chấm điểm phát âm dựa trên thuật toán Levenshtein (khoảng cách giữa văn bản đọc và văn bản mẫu).
 * - Phát âm mẫu bằng TTS.
 */
class SpeakingPracticeView extends StatefulWidget {
  const SpeakingPracticeView({Key? key}) : super(key: key);

  @override
  State<SpeakingPracticeView> createState() => _SpeakingPracticeViewState();
}

class _SpeakingPracticeViewState extends State<SpeakingPracticeView> {
  final CourseController controller = Get.find<CourseController>();
  late stt.SpeechToText _speech;
  bool _isListening = false;      // Trạng thái đang ghi âm
  String _text = '';              // Văn bản nhận diện được
  double _confidence = 1.0;       // Độ tin cậy của nhận diện

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _requestPermission(); // Yêu cầu quyền Micro ngay khi vào trang
  }

  /**
   * Yêu cầu và kiểm tra quyền truy cập Microphone.
   */
  void _requestPermission() async {
    var status = await Permission.microphone.status;
    if (status.isDenied) {
      var result = await Permission.microphone.request();
      if (result.isGranted) {
        _isListening = true;
      } else if (result.isPermanentlyDenied) {
        _isListening = false;
        SnackBarCustom.GetSnackBarError(
            title: 'Lỗi',
            content: 'Bạn cần cấp phép sử dụng micro để sử dụng chức năng này');
      } else {
        _isListening = false;
        Get.snackbar(
          'Lỗi', 'Bạn cần cấp quyền microphone để tiếp tục.',
          backgroundColor: Colors.red, colorText: Colors.white,
        );
      }
    } else if (status.isGranted) {
      _isListening = true;
    }
  }

  /**
   * Bắt đầu hoặc dừng lắng nghe giọng nói.
   */
  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) => print('onStatus: $val'),
        onError: (val) {
          // Xử lý các lỗi như không bắt được âm thanh hoặc hết thời gian
          if (val.errorMsg == "error_speech_timeout" || val.errorMsg == "error_no_match") {
            if (mounted) setState(() => _isListening = false);
            controller.incorrectWords.value = "❌ Unrelated sound. Please try again.";
          }
        },
      );
      if (available) {
        if (mounted) setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            if (mounted) {
              setState(() {
                _text = val.recognizedWords;
                if (val.hasConfidenceRating && val.confidence > 0) {
                  _confidence = val.confidence;
                }
                controller.recognizedText.value = _text;

                // Tự động tính điểm sau khi người dùng ngừng nói
                if (!_isListening) {
                  _calculateScore();
                }
              });
            }
          },
        );
      }
    } else {
      if (mounted) setState(() => _isListening = false);
      _speech.stop();
      _calculateScore(); // Tính điểm ngay khi bấm dừng
    }
  }

  /**
   * Thuật toán tính khoảng cách Levenshtein để so sánh hai chuỗi văn bản.
   * Dùng để đo lường mức độ tương đồng giữa từ người dùng nói và văn bản mẫu.
   */
  int calculateLevenshteinDistance(String s1, String s2) {
    int m = s1.length;
    int n = s2.length;
    List<List<int>> d = List.generate(m + 1, (i) => List<int>.filled(n + 1, 0));

    for (int i = 0; i <= m; i++) d[i][0] = i;
    for (int j = 0; j <= n; j++) d[0][j] = j;

    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        int cost = (s1[i - 1] == s2[j - 1]) ? 0 : 1;
        d[i][j] = [
          d[i - 1][j] + 1,
          d[i][j - 1] + 1,
          d[i - 1][j - 1] + cost
        ].reduce((a, b) => a < b ? a : b);
      }
    }
    return d[m][n];
  }

  /**
   * Tính toán điểm số phát âm dựa trên văn bản nhận diện được.
   */
  void _calculateScore() {
    try {
      String recognizedText = controller.recognizedText.value.toLowerCase();
      String correctText = "";

      // Lấy văn bản mẫu dựa trên phần luyện tập hiện tại
      if (controller.currentSpeakingPart.value == 1) {
        correctText = controller.speakingTopicData.value.vocabulary[controller.currentQuestionIndex.value].toLowerCase();
      } else if (controller.currentSpeakingPart.value == 2) {
        correctText = controller.speakingTopicData.value.sentences[controller.currentQuestionIndex.value].toLowerCase();
      } else if (controller.currentSpeakingPart.value == 3) {
        correctText = controller.speakingTopicData.value.paragraph.toLowerCase();
      }

      if (recognizedText.isEmpty || correctText.isEmpty) {
        controller.pronunciationScore.value = 0;
        controller.incorrectWords.value = "❌ Unrelated sound. Please try again.";
        return;
      }

      // Chấm điểm dựa trên tỉ lệ sai khác
      int distance = calculateLevenshteinDistance(recognizedText, correctText);
      double score = (1 - (distance / correctText.length)) * 100;
      score = score.clamp(0.0, 100.0);

      controller.pronunciationScore.value = score.roundToDouble();
      controller.incorrectWords.value = score >= 50 ? "Good" : "Passed";
    } catch (e) {
      print("Lỗi khi tính điểm phát âm: $e");
    }
  }

  /**
   * Quay lại câu hỏi trước.
   */
  void _previousQuestion() {
    _clearData();
    controller.previousQuestion();
  }

  /**
   * Chuyển sang câu hỏi kế tiếp.
   */
  void _nextQuestion() {
    _clearData();
    controller.nextQuestion();
  }

  /**
   * Làm sạch dữ liệu nhận diện của câu hiện tại.
   */
  void _clearData() {
    controller.recognizedText.value = "";
    controller.incorrectWords.value = "";
    controller.pronunciationScore.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
            'Luyện Nói - ${controller.speakingTopicData.value.topicName}',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.color_appbar,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Thanh trạng thái phần luyện tập và số thứ tự câu
            Container(
              padding: const EdgeInsets.all(8.0),
              color: Colors.green,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(() => Text(
                        "Phần ${controller.currentSpeakingPart.value} - Câu ${controller.currentQuestionIndex.value + 1} / ${controller.currentSpeakingPart.value == 1 ? controller.speakingTopicData.value.vocabulary.length : controller.currentSpeakingPart.value == 2 ? controller.speakingTopicData.value.sentences.length : 1}",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      )),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Cột trái: Văn bản mẫu và phát âm mẫu ---
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Look, listen and repeat", style: TextStyle(fontSize: 18.0)),
                        const SizedBox(height: 16.0),
                        // Ảnh minh họa bài luyện
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 150),
                          child: Obx(() => Image.network(
                                controller.speakingTopicData.value.imageUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const SizedBox(height: 150, child: Icon(Icons.image, size: 50)),
                              )),
                        ),
                        const SizedBox(height: 16.0),
                        // Nút loa và văn bản cần đọc
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconButton(
                              onPressed: () => controller.speakCurrentSentence(),
                              icon: const Icon(Icons.play_circle_outline, size: 40),
                            ),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Obx(() {
                                String textToDisplay = "";
                                if (controller.currentSpeakingPart.value == 1) {
                                  textToDisplay = controller.speakingTopicData.value.vocabulary[controller.currentQuestionIndex.value];
                                } else if (controller.currentSpeakingPart.value == 2) {
                                  textToDisplay = controller.speakingTopicData.value.sentences[controller.currentQuestionIndex.value];
                                } else if (controller.currentSpeakingPart.value == 3) {
                                  textToDisplay = controller.speakingTopicData.value.paragraph;
                                }
                                return Text(textToDisplay, style: const TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold));
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  // --- Cột phải: Khu vực ghi âm và kết quả ---
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // Hướng dẫn luyện tập
                        Obx(() {
                          String instructionText = "";
                          String textToDisplay = "";

                          if (controller.currentSpeakingPart.value == 1) {
                            instructionText = "Hãy đọc to từ:";
                            textToDisplay = controller.speakingTopicData.value.vocabulary[controller.currentQuestionIndex.value];
                          } else if (controller.currentSpeakingPart.value == 2) {
                            instructionText = "Hãy đọc to câu:";
                            textToDisplay = controller.speakingTopicData.value.sentences[controller.currentQuestionIndex.value];
                          } else if (controller.currentSpeakingPart.value == 3) {
                            instructionText = "Hãy đọc to đoạn văn sau:";
                            textToDisplay = controller.speakingTopicData.value.paragraph ?? "Không có đoạn văn nào!";
                          }

                          return Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8.0),
                              color: Colors.purple[50],
                            ),
                            child: Text("$instructionText\n$textToDisplay", textAlign: TextAlign.center, style: const TextStyle(fontSize: 16.0)),
                          );
                        }),
                        const SizedBox(height: 32.0),
                        // Nút Micro lớn để ghi âm
                        InkWell(
                          onTap: () => _listen(),
                          child: Container(
                            width: 120, height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isListening ? Colors.red : Colors.green,
                            ),
                            child: Icon(_isListening ? Icons.stop : Icons.mic, size: 60, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 32.0),
                        // Kết quả nhận diện và điểm số
                        Obx(() => Text("Bạn nói: ${controller.recognizedText.value}", style: const TextStyle(fontSize: 16))),
                        const SizedBox(height: 20),
                        Obx(() => Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                              decoration: BoxDecoration(
                                color: controller.incorrectWords.value.contains("❌") || controller.incorrectWords.value == "Passed"
                                    ? Colors.pink[100] : Colors.green[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text("Kết quả: ${controller.incorrectWords.value}", style: const TextStyle(fontSize: 16)),
                            )),
                        const SizedBox(height: 20),
                        Obx(() => Text("Điểm phát âm: ${controller.pronunciationScore.value}%", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                        const SizedBox(height: 20),
                        // Điều hướng Trái/Phải
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: _previousQuestion,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey, minimumSize: const Size(40, 40)),
                              child: const Icon(Icons.arrow_back_ios),
                            ),
                            ElevatedButton(
                              onPressed: _nextQuestion,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple[100], minimumSize: const Size(40, 40)),
                              child: const Icon(Icons.arrow_forward_ios),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
