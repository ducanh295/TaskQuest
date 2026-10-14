import 'package:flutter/material.dart';
import '../theme/system_colors.dart';

// thong bao noi o dau man hinh, dung Overlay de phu tren moi thu (ke ca BottomNav)

class SnackbarHelper {
  static void showSuccess(BuildContext context, String message) {
    _showCustomSnackbar(
      context: context,
      message: message,
      title: 'SUCCESS',
      icon: Icons.check_circle_outline,
      color: SystemColors.success,
      glowColor: SystemColors.success.withValues(alpha: 0.5),
    );
  }

  static void showError(BuildContext context, String message) {
    _showCustomSnackbar(
      context: context,
      message: message,
      title: 'ERROR',
      icon: Icons.error_outline,
      color: SystemColors.error,
      glowColor: SystemColors.error.withValues(alpha: 0.5),
    );
  }

  static void showWarning(BuildContext context, String message) {
    _showCustomSnackbar(
      context: context,
      message: message,
      title: 'WARNING',
      icon: Icons.warning_amber_rounded,
      color: SystemColors.goldYellow,
      glowColor: SystemColors.goldYellow.withValues(alpha: 0.5),
    );
  }

  static void showInfo(BuildContext context, String message) {
    _showCustomSnackbar(
      context: context,
      message: message,
      title: 'SYSTEM',
      icon: Icons.info_outline,
      color: SystemColors.neonCyan,
      glowColor: SystemColors.neonCyan.withValues(alpha: 0.5),
    );
  }

  // tao OverlayEntry roi tu xoa sau 3 giay
  static void _showCustomSnackbar({
    required BuildContext context,
    required String message,
    required String title,
    required IconData icon,
    required Color color,
    required Color glowColor,
  }) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => _TopSnackbar(
        title: title,
        message: message,
        icon: icon,
        color: color,
        glowColor: glowColor,
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }
}

class _TopSnackbar extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final Color glowColor;

  const _TopSnackbar({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    required this.glowColor,
  });

  @override
  State<_TopSnackbar> createState() => _TopSnackbarState();
}

class _TopSnackbarState extends State<_TopSnackbar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    // animation truot tu tren xuong, Curves.easeOutBack = hieu ung nay nhe
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _offsetAnimation = Tween<Offset>(begin: const Offset(0.0, -1.0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    // 2.5 giay sau chay nguoc (truot len) de tu dong an
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: SlideTransition(
          position: _offsetAnimation,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: SystemColors.black.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: widget.color, width: 2),
              boxShadow: [
                BoxShadow(color: widget.glowColor, blurRadius: 15, spreadRadius: 2),
              ],
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: widget.color, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(color: widget.color, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.message,
                        style: const TextStyle(color: SystemColors.white, fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
