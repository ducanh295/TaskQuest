import 'package:flutter/material.dart';

abstract class SystemColors {
  // --- NỀN ---
  static const background = Color(0xFF000000);    // Đen tuyền (nền app)
  static const panelBg    = Color(0xFF0A0A14);    // Đen xanh (nền card/panel)
  // --- VIỀN & ACCENT ---
  static const neonCyan   = Color(0xFF00E5FF);    // Cyan phát sáng (màu chủ đạo)
  static const neonCyanDim = Color(0x4000E5FF);   // Cyan mờ (0x40 = 25% opacity)
  // --- STAT BARS ---
  static const hpRed      = Color(0xFFFF1744);    // Đỏ neon (thanh máu)
  static const energyCyan = Color(0xFF00E5FF);     // Cyan (thanh năng lượng)
  static const expWhite   = Color(0xFFFFFFFF);     // Trắng (thanh kinh nghiệm)
  static const goldYellow = Color(0xFFFFD740);     // Vàng neon (tiền Gold)
  // --- DIFFICULTY TAGS ---
  static const rankEasy   = Color(0xFF00E676);    // Xanh lá (Rank E - Dễ)
  static const rankMedium = Color(0xFFFFC400);    // Vàng amber (Rank C - Vừa)
  static const rankHard   = Color(0xFFFF1744);    // Đỏ (Rank S - Khó)
  // --- TEXT ---
  static const textPrimary   = Color(0xFFFFFFFF); // Trắng (chữ chính)
  static const textSecondary = Color(0xFF666680); // Xám xanh (chữ phụ)
  // --- NÚT ---
  static const buttonDisabled = Color(0xFF333340); // Xám tối (nút không bấm được)

  // --- MÀU CƠ BẢN ---
  static const black       = Color(0xFF000000);
  static const white       = Color(0xFFFFFFFF);
  static const transparent = Colors.transparent;

  // --- TRẠNG THÁI (STATUS) ---
  static const success     = Color(0xFF4CAF50); // Xanh lá
  static const error       = Color(0xFFFF5252); // Đỏ
  static const action      = Color(0xFF2196F3); // Xanh dương
  static const warning     = Color(0xFFFFAB40); // Cam

  // --- CHARACTER PHASES ---
  static const phase1Glow  = Color(0xFF4488FF); // Xanh thấp
  static const phase2Glow  = Color(0xFF9933FF); // Tím ma quỷ
  static const phase3Glow  = Color(0xFFFFFFFF); // Trắng thánh
  static const phase4Glow  = Color(0xFFFF4444); // Đỏ quỷ
  static const phase5Glow  = Color(0xFFFFD700); // Vàng hoàng kim

  static const phase2Shadow = Color(0xFF6600CC); // Tím đậm
  static const phase3Shadow = Color(0xFFCCBB88); // Vàng cổ
  static const phase4Shadow = Color(0xFFFF8800); // Cam lửa
  static const phase5Shadow = Color(0xFFFFAA00); // Vàng cam

  static const pedestalBase = Color(0xFF050510); // Bệ đứng nhân vật
}
