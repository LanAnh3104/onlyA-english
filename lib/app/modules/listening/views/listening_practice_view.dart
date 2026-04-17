// ignore_for_file: prefer_const_constructors, library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/listening_controller.dart';
import 'package:onlya_english/app/routes/app_pages.dart';
import 'package:onlya_english/app/routes/app_routes.dart';

/**
 * Màn hình luyện nghe chính (ListeningPracticeView).
 * Chịu trách nhiệm phát âm thanh và hiển thị văn bản (Transcript) nếu được yêu cầu:
 * - Sử dụng [AudioPlayer] để quản lý việc phát âm thanh (từ URL hoặc Asset).
 * - Hiển thị thanh tiến trình (Slider) để người dùng có thể tua âm thanh.
 * - Cho phép bật/tắt hiển thị đoạn văn bản nghe (Transcript) để hỗ trợ người học.
 * - Nút chuyển hướng sang màn hình Quiz để kiểm tra mức độ hiểu.
 */
class ListeningPracticeView extends StatefulWidget {
  const ListeningPracticeView({super.key});

  @override
  _ListeningPracticeViewState createState() => _ListeningPracticeViewState();
}

class _ListeningPracticeViewState extends State<ListeningPracticeView> {
  late AudioPlayer _audioPlayer; // Trình phát âm thanh
  final ListeningController controller = Get.find<ListeningController>();
  
  // Các trạng thái hiển thị UI
  bool _showTranscript = false;  // Hiển thị đoạn văn bản nghe
  bool _isAudioLoading = false;   // Trạng thái đang tải âm thanh
  String? _errorMessage;         // Thông báo lỗi nếu có

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _loadCurrentAudio(); // Tải âm thanh ngay khi vào màn hình
  }

  /**
   * Tải tệp âm thanh cho phần hiện tại của bài học.
   * Xử lý cả đường dẫn Internet (URL) và tệp cục bộ (Asset).
   */
  Future<void> _loadCurrentAudio() async {
    try {
      setState(() {
        _isAudioLoading = true;
        _errorMessage = null;
      });
      
      final lessonData = controller.selectedLesson.value;
      if (lessonData == null) return;

      final sections = lessonData['sections'] as List<dynamic>? ?? [];
      if (sections.isEmpty || controller.currentSectionIndex.value >= sections.length) {
        setState(() => _isAudioLoading = false);
        return;
      }

      final currentSection = sections[controller.currentSectionIndex.value] as Map<String, dynamic>;
      String audioPath = (currentSection['audio'] as String? ?? "").replaceAll('"', '').trim();

      if (audioPath.isEmpty) {
        setState(() {
          _isAudioLoading = false;
          _errorMessage = "Không tìm thấy tệp âm thanh.";
        });
        return;
      }

      // Xác định nguồn âm thanh là URL hay cục bộ
      if (audioPath.startsWith('http')) {
        await _audioPlayer.setUrl(audioPath);
      } else {
        await _audioPlayer.setAsset(audioPath);
      }
    } catch (e) {
      debugPrint("Lỗi tải âm thanh: $e");
      setState(() => _errorMessage = "Lỗi nạp dữ liệu âm thanh.");
    } finally {
      if (mounted) {
        setState(() => _isAudioLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose(); // Giải phóng bộ nhớ trình phát
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final lesson = controller.selectedLesson.value;
      if (lesson == null) return const Scaffold(body: Center(child: Text('Không có dữ liệu')));

      final sections = lesson['sections'] as List<dynamic>? ?? [];
      if (sections.isEmpty) return const Scaffold(body: Center(child: Text('Bài học trống')));

      final idx = controller.currentSectionIndex.value.clamp(0, sections.length - 1);
      final currentSection = sections[idx] as Map<String, dynamic>;

      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.background,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Get.back(),
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
          ),
          title: Text(
            lesson['title'] ?? 'Bài học',
            style: GoogleFonts.outfit(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildProgressHeader(sections.length),
                const SizedBox(height: 32),
                _buildAudioCard(currentSection),
                const SizedBox(height: 32),
                _buildTranscriptSection(currentSection),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNav(sections.length),
      );
    });
  }

  /**
   * Thành phần: Hiển thị thanh tiến trình của bài học.
   */
  Widget _buildProgressHeader(int total) {
    double progress = (controller.currentSectionIndex.value + 1) / total;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Tiến độ học', style: GoogleFonts.outfit(fontSize: 14, color: AppTheme.textSecondary)),
            Text('${(progress * 100).toInt()}%', style: GoogleFonts.outfit(fontSize: 14, color: AppTheme.primary, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: AppTheme.primary.withOpacity(0.1),
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
          minHeight: 6,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }

  /**
   * Thành phần: Thẻ trình phát âm thanh (Visualizer & Controls).
   */
  Widget _buildAudioCard(Map<String, dynamic> section) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
            child: _isAudioLoading 
                ? const CircularProgressIndicator()
                : Icon(Icons.music_note_rounded, size: 40, color: AppTheme.primary),
          ),
          if (_errorMessage != null) 
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 24),
          // Luồng theo dõi thời gian âm thanh
          StreamBuilder<Duration?>(
            stream: _audioPlayer.positionStream,
            builder: (context, snapshot) {
              final position = snapshot.data ?? Duration.zero;
              final total = _audioPlayer.duration ?? Duration.zero;
              return Column(
                children: [
                  Slider(
                    value: position.inSeconds.toDouble().clamp(0.0, total.inSeconds.toDouble() > 0 ? total.inSeconds.toDouble() : 1.0),
                    max: total.inSeconds.toDouble() > 0 ? total.inSeconds.toDouble() : 1.0,
                    onChanged: (value) => _audioPlayer.seek(Duration(seconds: value.toInt())),
                    activeColor: AppTheme.primary,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(position), style: const TextStyle(fontSize: 12)),
                      Text(_formatDuration(total), style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Nút phát / Tạm dừng
          StreamBuilder<PlayerState>(
            stream: _audioPlayer.playerStateStream,
            builder: (context, snapshot) {
              final playing = snapshot.data?.playing ?? false;
              return IconButton(
                iconSize: 64,
                icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_filled, color: AppTheme.primary),
                onPressed: () => playing ? _audioPlayer.pause() : _audioPlayer.play(),
              );
            },
          ),
        ],
      ),
    );
  }

  /**
   * Thành phần: Đoạn văn bản nghe (Transcript) có thể bật/tắt.
   */
  Widget _buildTranscriptSection(Map<String, dynamic> section) {
    final transcript = section['transcript'] ?? 'Chưa có văn bản cho phần này.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Transcript', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
            Switch(
              value: _showTranscript, 
              onChanged: (v) => setState(() => _showTranscript = v),
              activeColor: AppTheme.primary,
            ),
          ],
        ),
        if (_showTranscript) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              transcript, 
              style: GoogleFonts.outfit(fontSize: 16, height: 1.5, color: AppTheme.textPrimary)
            ),
          ),
        ],
      ],
    );
  }

  /**
   * Thành phần: Nút hành động chính ở dưới cùng.
   */
  Widget _buildBottomNav(int total) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: ElevatedButton(
        onPressed: () {
          _audioPlayer.pause();
          Get.toNamed(AppRoutes.LISTENING_QUIZ);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Text('BẮT ĐẦU LÀM BÀI TẬP', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  /**
   * Định dạng thời gian (Giờ:Phút).
   */
  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }
}
