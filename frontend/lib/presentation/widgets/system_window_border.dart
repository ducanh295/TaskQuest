import 'package:flutter/material.dart';
import '../../core/theme/system_colors.dart';

// Card/Box viền Sci-Fi / Cyberpunk cao cấp
class SystemWindowBorder extends StatelessWidget {
  final Widget? child;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  const SystemWindowBorder({
    super.key,
    this.child,
    this.borderColor = SystemColors.neonCyan,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SystemWindowPainter(
        borderColor: borderColor,
        bgColor: backgroundColor ?? SystemColors.panelBg.withValues(alpha: 0.95),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class _SystemWindowPainter extends CustomPainter {
  final Color borderColor;
  final Color bgColor;

  _SystemWindowPainter({
    required this.borderColor,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    
    // Kích thước vát góc (chamfer)
    const cut = 16.0; 
    
    // === Hình dáng cơ bản (Bất đối xứng: Vát góc Trái-Trên và Phải-Dưới) ===
    final pathPanel = Path()
      ..moveTo(cut, 0)
      ..lineTo(w, 0)          // Góc Phải-Trên vuông
      ..lineTo(w, h - cut)
      ..lineTo(w - cut, h)    // Góc Phải-Dưới vát
      ..lineTo(0, h)          // Góc Trái-Dưới vuông
      ..lineTo(0, cut)        // Góc Trái-Trên vát
      ..close();
      
    // 1. Background Fill
    canvas.drawPath(pathPanel, Paint()..color = bgColor);
    
    // Gradient overlay chéo
    canvas.save();
    canvas.clipPath(pathPanel);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [borderColor.withValues(alpha: 0.25), Colors.transparent, borderColor.withValues(alpha: 0.15)],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    // Scanlines siêu mờ
    final scanPaint = Paint()..color = borderColor.withValues(alpha: 0.03)..strokeWidth = 1.0;
    for(double y = 0; y < h; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(w, y), scanPaint);
    }
    canvas.restore();

    // 2. Viền mỏng bao quanh form cơ bản
    final paintThin = Paint()
      ..color = borderColor.withValues(alpha: 0.4)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(pathPanel, paintThin);

    // Các brush dùng chung cho họa tiết cơ khí
    final paintThick = Paint()
      ..color = borderColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
      
    final paintGlow = Paint()
      ..color = borderColor.withValues(alpha: 0.6)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      
    final paintSolid = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;

    // 3. Họa tiết góc Trái-Trên (Top-Left Chamfer)
    final pathTL = Path()
      ..moveTo(0, cut + 8)
      ..lineTo(0, cut)
      ..lineTo(cut, 0)
      ..lineTo(cut + 20, 0);
    canvas.drawPath(pathTL, paintGlow);
    canvas.drawPath(pathTL, paintThick);
    
    // Hình tam giác công nghệ nổi bên trong góc Trái-Trên
    final pathTLTri = Path()
      ..moveTo(5, cut)
      ..lineTo(cut, 5)
      ..lineTo(cut, cut)
      ..close();
    canvas.drawPath(pathTLTri, paintSolid);

    // 4. Họa tiết góc Phải-Dưới (Bottom-Right Chamfer)
    final pathBR = Path()
      ..moveTo(w, h - cut - 8)
      ..lineTo(w, h - cut)
      ..lineTo(w - cut, h)
      ..lineTo(w - cut - 20, h);
    canvas.drawPath(pathBR, paintGlow);
    canvas.drawPath(pathBR, paintThick);
    
    // Hình tam giác công nghệ nổi bên trong góc Phải-Dưới
    final pathBRTri = Path()
      ..moveTo(w - 5, h - cut)
      ..lineTo(w - cut, h - 5)
      ..lineTo(w - cut, h - cut)
      ..close();
    canvas.drawPath(pathBRTri, paintSolid);

    // 5. Họa tiết góc Phải-Trên (Top-Right Square Corner)
    final pathTR = Path()
      ..moveTo(w - 20, 0)
      ..lineTo(w, 0)
      ..lineTo(w, 20);
    canvas.drawPath(pathTR, paintGlow);
    canvas.drawPath(pathTR, Paint()
      ..color = borderColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter);
      
    // Chấm vuông định vị tại góc Phải-Trên
    canvas.drawRect(Rect.fromLTWH(w - 7, 3, 4, 4), paintSolid);

    // 6. Họa tiết góc Trái-Dưới (Bottom-Left Square Corner)
    final pathBL = Path()
      ..moveTo(20, h)
      ..lineTo(0, h)
      ..lineTo(0, h - 20);
    canvas.drawPath(pathBL, paintGlow);
    canvas.drawPath(pathBL, Paint()
      ..color = borderColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter);
      
    // Chấm vuông định vị tại góc Trái-Dưới
    canvas.drawRect(Rect.fromLTWH(3, h - 7, 4, 4), paintSolid);

    // 7. Chi tiết vạch chia quang học (Optical Dashes) trên các cạnh
    // Cạnh trên (Top edge)
    canvas.drawLine(Offset(w/2 - 15, 0), Offset(w/2 + 15, 0), Paint()
      ..color = borderColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke);
      
    // Cạnh dưới (Bottom edge) - vạch đứt khúc
    for(int i=0; i<3; i++) {
      double x = w/2 - 12 + i * 12;
      canvas.drawLine(Offset(x, h), Offset(x + 6, h), paintThick);
    }
    
    // Cạnh phải (Right edge) - vạch cảnh báo
    for(int i=0; i<4; i++) {
      double y = h/2 - 15 + i * 8;
      canvas.drawLine(Offset(w, y), Offset(w, y + 4), paintThick);
    }
    
    // Cạnh trái (Left edge)
    for(int i=0; i<4; i++) {
      double y = h/2 - 15 + i * 8;
      canvas.drawLine(Offset(0, y), Offset(0, y + 4), paintThick);
    }
  }

  @override
  bool shouldRepaint(covariant _SystemWindowPainter old) =>
      old.borderColor != borderColor || old.bgColor != bgColor;
}

// =====================================================
// SCREEN FRAME: Sếp bảo có thể bỏ qua viền màn hình vì vướng scroll,
// nên em chuyển nó thành 1 Widget rỗng (chỉ return child) để không phá vỡ code cũ.
// =====================================================
class SystemScreenFrame extends StatelessWidget {
  final Widget child;
  final Color borderColor;

  const SystemScreenFrame({
    super.key,
    required this.child,
    this.borderColor = SystemColors.neonCyan,
  });

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
