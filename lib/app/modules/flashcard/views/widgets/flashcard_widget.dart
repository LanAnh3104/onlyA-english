import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';

/**
 * Thành phần thẻ Flashcard (FlashcardWidget).
 * Hiển thị thông tin từ vựng với các tính năng:
 * - Hiệu ứng lật thẻ (Front/Back) bằng FlipCard.
 * - Phát âm giọng đọc tiếng Anh (Text-To-Speech) khi nhấn vào biểu tượng loa.
 * - Hiển thị phiên âm, từ loại và định nghĩa tiếng Việt.
 */
class FlashcardWidget extends StatelessWidget {
  final String word;         // Từ tiếng Anh
  final String description;  // Từ loại và định nghĩa (Dạng "loại: nghĩa")
  final String pronounce;    // Phiên âm (Dạng /.../)

  FlashcardWidget({
    super.key,
    required this.word,
    required this.description,
    required this.pronounce,
  });

  // Khởi tạo đối tượng FlutterTts để chuyển văn bản thành giọng nói
  final FlutterTts flutterTts = FlutterTts();

  /**
   * Hàm thực hiện phát âm từ vựng.
   * Cấu hình ngôn ngữ tiếng Anh (en-US) và độ cao giọng mặc định.
   */
  void _speak() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(word);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 220),
      child: SizedBox(
        child: FlipCard(
          front: _buildFrontCard(), // Mặt trước: Từ vựng và phát âm
          back: _buildBackCard(),   // Mặt sau: Định nghĩa tiếng Việt
        ),
      ),
    );
  }

  /**
   * Xây dựng mặt trước của Flashcard.
   */
  Widget _buildFrontCard() {
    return SizedBox(
      width: 300,
      child: Card(
        color: Colors.white,
        elevation: 4,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Nút loa để phát âm
                  GestureDetector(
                    onTap: _speak,
                    child: Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: Colors.blue[300],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.volume_up, size: 30, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Hiển thị từ vựng chính
                  Text(
                    word,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 40,
                      color: Color.fromARGB(255, 0, 125, 227),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Hiển thị từ loại và phiên âm
                  Text(
                    '() //',
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /**
   * Xây dựng mặt sau của Flashcard.
   */
  Widget _buildBackCard() {
    return SizedBox(
      width: 300,
      child: Card(
        color: const Color(0xFFF0F9FF),
        elevation: 4,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Nghĩa của từ:',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blueGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Hiển thị định nghĩa tiếng Việt (lấy phần sau dấu ':')
                  Text(
                    description.contains(':')
                        ? description.split(RegExp(r':'))[1].trim().substring(0, 1).toUpperCase() +
                          description.split(RegExp(r':'))[1].trim().substring(1)
                        : description.substring(0, 1).toUpperCase() +
                          description.substring(1),
                    style: GoogleFonts.roboto(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}