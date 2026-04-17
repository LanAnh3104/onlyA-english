import 'package:flutter/material.dart';

/**
 * Công cụ vẽ sóng nước tùy chỉnh (WaterWavePainter).
 * Sử dụng CustomPainter để vẽ các đường cong Bezier tạo hiệu ứng sóng nước nhấp nhô.
 * Độ cao của sóng được điều chỉnh dựa trên tham số waveHeight.
 */
class WaterWavePainter extends CustomPainter {
  final double waveHeight; // Tham số điều khiển độ cao/vị trí của sóng

  WaterWavePainter(this.waveHeight);

  @override
  void paint(Canvas canvas, Size size) {
    // Cấu hình cọ vẽ (màu xanh dương trong suốt, đổ đầy vùng chọn)
    Paint paint = Paint()
      ..color = Colors.blue.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // Vẽ hình dáng sóng bằng Path và đường cong QuadraticBezier
    Path path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(
      size.width * 0.25, size.height - waveHeight * 50,
      size.width * 0.5, size.height - waveHeight * 100,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height - waveHeight * 150,
      size.width, size.height - waveHeight * 200,
    );
    path.lineTo(size.width, size.height);
    path.close();

    // Vẽ lên Canvas
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true; // Luôn vẽ lại để tạo hiệu ứng chuyển động mượt mà
  }
}
