import 'package:flutter/material.dart';
import '../../../../models/essay_model.dart';

/**
 * Giao diện Chi tiết Bài luận (EssayDetailView).
 * Hiển thị danh sách tất cả các lần viết của một chủ đề cụ thể.
 * Sử dụng cơ chế thẻ có thể mở rộng (Expandable Cards) để xem nội dung đầy đủ và phản hồi.
 */
class EssayDetailView extends StatefulWidget {
  final List<Essay> essays; // Danh sách các bài luận của chủ đề được chọn

  const EssayDetailView({super.key, required this.essays});

  @override
  _EssayDetailViewState createState() => _EssayDetailViewState();
}

class _EssayDetailViewState extends State<EssayDetailView> {
  int? expandedIndex; // Lưu chỉ số (index) của thẻ đang được mở rộng

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Bài luận', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: widget.essays.length,
          itemBuilder: (context, index) {
            final essay = widget.essays[index];
            return EssayCard(
              essay: essay,
              isExpanded: expandedIndex == index, // Kiểm tra trạng thái mở rộng
              onTap: () {
                setState(() {
                  if (expandedIndex == index) {
                    expandedIndex = null; // Thu lại nếu đang mở
                  } else {
                    expandedIndex = index; // Mở thẻ mới và tự đóng thẻ cũ
                  }
                });
              },
            );
          },
        ),
      ),
    );
  }
}

/**
 * Thành phần hiển thị từng bài luận dưới dạng thẻ (EssayCard).
 */
class EssayCard extends StatelessWidget {
  final Essay essay;
  final bool isExpanded;
  final VoidCallback onTap;

  const EssayCard({super.key, required this.essay, required this.isExpanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị chủ đề bài luận
              Text(
                essay.topic,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 8),
              // Hiển thị phần tóm tắt ngắn gọn
              Text(
                essay.content.length > 100
                    ? '${essay.content.substring(0, 100)}...'
                    : essay.content,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              // Ngày tạo bài luận
              Text(
                'Ngày tạo: ${essay.createdAt}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              
              // Nếu thẻ đang được mở rộng, hiển thị thêm nội dung đầy đủ và Phản hồi
              if (isExpanded) ...[
                const SizedBox(height: 16),
                const Divider(),
                const Text(
                  'Nội dung đầy đủ:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  essay.content,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Phản hồi & Sửa lỗi:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueAccent),
                ),
                const SizedBox(height: 8),
                Text(
                  essay.feedback,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 14),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
