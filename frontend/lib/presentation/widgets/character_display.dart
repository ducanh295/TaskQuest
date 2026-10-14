import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/system_colors.dart';

// hien thi nhan vat voi hieu ung: lo lung, glow, hat sang, mau doi theo stage (1-5)
class CharacterDisplay extends StatefulWidget {
  final int stage;
  final double height;

  const CharacterDisplay({
    super.key,
    this.stage = 1,
    this.height = 300,
  });

  @override
  State<CharacterDisplay> createState() => _CharacterDisplayState();
}

class _CharacterDisplayState extends State<CharacterDisplay>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _glowController;
  late AnimationController _particleController;

  // Map stage → asset path
  String get _assetPath {
    final phase = widget.stage.clamp(1, 5);
    // Tạm thời dùng lại ảnh phase-4 cho phase 5 để tránh lỗi thiếu file
    if (phase == 5) return 'assets/Character/phase-4.png';
    return 'assets/Character/phase-$phase.png';
  }

  // mau glow doi theo stage, stage cao => mau manh hon
  Color get _primaryGlow {
    switch (widget.stage) {
      case 1: return SystemColors.phase1Glow;
      case 2: return SystemColors.phase2Glow;
      case 3: return SystemColors.phase3Glow;
      case 4: return SystemColors.phase4Glow;
      case 5: return SystemColors.phase5Glow;
      default: return SystemColors.neonCyan;
    }
  }

  Color get _secondaryGlow {
    switch (widget.stage) {
      case 1: return SystemColors.neonCyan;
      case 2: return SystemColors.phase2Shadow;
      case 3: return SystemColors.phase3Shadow;
      case 4: return SystemColors.phase4Shadow;
      case 5: return SystemColors.phase5Shadow;
      default: return SystemColors.neonCyan;
    }
  }

  @override
  void initState() {
    super.initState();
    // Hiệu ứng trôi lên trôi xuống
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    // Hiệu ứng glow nhấp nháy
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    // Hiệu ứng hạt sáng quay tròn
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CharacterFramePainter(
        borderColor: _primaryGlow,
        stage: widget.stage,
      ),
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: ClipPath(
          clipper: _OctagonClipper(),
          child: Stack(
            alignment: Alignment.center,
            children: [
            _buildBackground(),
            _buildAura(),
            _buildParticles(),
            _buildCharacter(),
            _buildPedestal(),
            _buildStageLabel(),
          ],
        ),
      ),
      )
    );
  }

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final opacity = 0.05 + _glowController.value * 0.08;
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.3),
              radius: 0.8,
              colors: [
                _primaryGlow.withValues(alpha: opacity),
                SystemColors.pedestalBase,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAura() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final scale = 0.95 + _glowController.value * 0.1;
        final opacity = 0.15 + _glowController.value * 0.15;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 160,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _primaryGlow.withValues(alpha: opacity),
                  blurRadius: 60,
                  spreadRadius: 20,
                ),
                BoxShadow(
                  color: _secondaryGlow.withValues(alpha: opacity * 0.5),
                  blurRadius: 80,
                  spreadRadius: 30,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size(double.infinity, widget.height),
          painter: _ParticlePainter(
            progress: _particleController.value,
            color: _primaryGlow,
            secondaryColor: _secondaryGlow,
          ),
        );
      },
    );
  }

  // math.sin tao chuyen dong hinh sin muot ma (len => xuong => len)
  Widget _buildCharacter() {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        final floatOffset = math.sin(_floatController.value * math.pi) * 8;
        return Transform.translate(
          offset: Offset(0, -floatOffset - 10),
          child: child,
        );
      },
      child: SizedBox(
        height: widget.height * 0.9,
        width: double.infinity,
        child: Transform.scale(
          scale: 1.2,
          alignment: Alignment.center,
          child: Image.asset(
            _assetPath,
            fit: BoxFit.fitHeight,
            colorBlendMode: BlendMode.dstATop,
          ),
        ),
      ),
    );
  }

  Widget _buildPedestal() {
    return Positioned(
      bottom: 28,
      child: AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          final glowIntensity = 0.3 + _glowController.value * 0.4;
          return Container(
            width: 140,
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _primaryGlow.withValues(alpha: glowIntensity),
                  _secondaryGlow.withValues(alpha: glowIntensity),
                  _primaryGlow.withValues(alpha: glowIntensity),
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: _primaryGlow.withValues(alpha: glowIntensity * 0.8),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: _secondaryGlow.withValues(alpha: glowIntensity * 0.4),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStageLabel() {
    final stageNames = {
      1: 'SHADOW KNIGHT',
      2: 'WRAITH BLADE',
      3: 'DEMON LORD',
      4: 'FALLEN ANGEL',
      5: '??? (AWAKENED)',
    };
    return Positioned(
      bottom: 8, left: 0, right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          decoration: BoxDecoration(
            color: SystemColors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _primaryGlow.withValues(alpha: 0.5)),
            boxShadow: [
              BoxShadow(
                color: _primaryGlow.withValues(alpha: 0.2),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'STAGE ${widget.stage}',
                style: TextStyle(
                  color: _primaryGlow,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Container(
                width: 1, height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: _primaryGlow.withValues(alpha: 0.3),
              ),
              Text(
                stageNames[widget.stage.clamp(1, 5)] ?? '',
                style: TextStyle(
                  color: _primaryGlow.withValues(alpha: 0.8),
                  fontSize: 9,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Clipper tạo khung bát giác (Octagon) cắt đi phần background tràn ra ngoài viền
class _OctagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    const cut = 24.0;
    return Path()
      ..moveTo(cut, 0)
      ..lineTo(w - cut, 0)
      ..lineTo(w, cut)
      ..lineTo(w, h - cut)
      ..lineTo(w - cut, h)
      ..lineTo(cut, h)
      ..lineTo(0, h - cut)
      ..lineTo(0, cut)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Khung Viền Nhân Vật "Epic"
class _CharacterFramePainter extends CustomPainter {
  final Color borderColor;
  final int stage; // Cấp độ càng cao, viền càng sáng và nhiều chi tiết

  _CharacterFramePainter({required this.borderColor, required this.stage});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const cut = 24.0; // Góc vát rất lớn cho nhân vật

    // 1. Path Bát giác (Octagon) chính
    final pathBase = Path()
      ..moveTo(cut, 0)
      ..lineTo(w - cut, 0)
      ..lineTo(w, cut)
      ..lineTo(w, h - cut)
      ..lineTo(w - cut, h)
      ..lineTo(cut, h)
      ..lineTo(0, h - cut)
      ..lineTo(0, cut)
      ..close();

    // Nền tối
    canvas.drawPath(pathBase, Paint()..color = SystemColors.pedestalBase);

    // Bút vẽ chính
    final paintThin = Paint()
      ..color = borderColor.withValues(alpha: 0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
      
    final paintThick = Paint()
      ..color = borderColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final paintGlow = Paint()
      ..color = borderColor.withValues(alpha: 0.6 + (stage * 0.05)) // Glow mạnh hơn theo stage
      ..strokeWidth = 6.0 + stage
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 12);

    // Vẽ viền cơ bản
    canvas.drawPath(pathBase, paintThin);

    // 2. Các Mảng Bracket Cơ Khí Ở 4 Góc
    void drawCornerBracket(double x, double y, bool isLeft, bool isTop) {
      double dx = isLeft ? 1 : -1;
      double dy = isTop ? 1 : -1;
      
      final bPath = Path()
        ..moveTo(x + 40 * dx, y)
        ..lineTo(x + cut * dx, y)
        ..lineTo(x, y + cut * dy)
        ..lineTo(x, y + 40 * dy);
        
      canvas.drawPath(bPath, paintGlow);
      canvas.drawPath(bPath, paintThick);
      
      // Họa tiết vạch song song ở góc
      final decoPaint = Paint()..color = borderColor..strokeWidth = 1.5;
      canvas.drawLine(Offset(x + 35*dx, y + 5*dy), Offset(x + 5*dx, y + 5*dy), decoPaint);
      canvas.drawLine(Offset(x + 5*dx, y + 5*dy), Offset(x + 5*dx, y + 35*dy), decoPaint);
    }

    drawCornerBracket(0, 0, true, true);     // TL
    drawCornerBracket(w, 0, false, true);    // TR
    drawCornerBracket(0, h, true, false);    // BL
    drawCornerBracket(w, h, false, false);   // BR

    // 3. Hệ thống Crosshair Target (Nhắm mục tiêu vào nhân vật)
    // Tự động thêm chi tiết nếu stage >= 3
    if (stage >= 2) {
      final targetPaint = Paint()
        ..color = borderColor.withValues(alpha: 0.7)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;

      // Crosshair trên
      canvas.drawLine(Offset(w/2, 10), Offset(w/2, 30), targetPaint);
      canvas.drawLine(Offset(w/2 - 10, 20), Offset(w/2 + 10, 20), targetPaint);
      
      // Crosshair dưới
      canvas.drawLine(Offset(w/2, h - 30), Offset(w/2, h - 10), targetPaint);
      canvas.drawLine(Offset(w/2 - 10, h - 20), Offset(w/2 + 10, h - 20), targetPaint);
      
      // Khung chữ nhật cảnh báo ở giữa cạnh trái phải
      canvas.drawRect(Rect.fromCenter(center: Offset(10, h/2), width: 4, height: 40), paintThick);
      canvas.drawRect(Rect.fromCenter(center: Offset(w - 10, h/2), width: 4, height: 40), paintThick);
    }
  }

  @override
  bool shouldRepaint(covariant _CharacterFramePainter old) =>
      old.borderColor != borderColor || old.stage != stage;
}

// CustomPainter: ve 12 hat sang bay theo quy dao elip quanh nhan vat
class _ParticlePainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color secondaryColor;

  _ParticlePainter({
    required this.progress,
    required this.color,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2 - 10;
    const particleCount = 12;

    for (int i = 0; i < particleCount; i++) {
      final angle = (i / particleCount) * 2 * math.pi + progress * 2 * math.pi;
      final radius = 60 + math.sin(angle * 2 + progress * math.pi) * 30;
      final x = centerX + math.cos(angle) * radius;
      final y = centerY + math.sin(angle) * radius * 0.5;

      final opacity = (0.3 + math.sin(angle + progress * math.pi * 4) * 0.3).clamp(0.0, 1.0);
      final particleSize = 1.5 + math.sin(angle * 3) * 1.0;

      // MaskFilter.blur: lam mo vien hat, tao cam giac phat sang
      final paint = Paint()
        ..color = (i % 2 == 0 ? color : secondaryColor).withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
