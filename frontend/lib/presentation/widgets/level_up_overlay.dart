import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/system_colors.dart';

// hieu ung Level-Up toan man hinh, dung Overlay phu tren ca BottomNav
// tu dong sau 6 giay hoac bam vao bat ky dau
class LevelUpOverlay extends StatefulWidget {
  final Map<String, dynamic> userStats;
  final VoidCallback onDismiss;

  const LevelUpOverlay({
    super.key,
    required this.userStats,
    required this.onDismiss,
  });

  @override
  State<LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<LevelUpOverlay>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late AnimationController _shockwaveController;
  late AnimationController _particleController;
  late AnimationController _textController;

  late Animation<double> _fadeAnim;
  late Animation<double> _pulseAnim;
  late Animation<double> _shockwaveAnim;
  late Animation<double> _shockwaveOpacity;
  late Animation<double> _textScale;
  late Animation<double> _textOpacity;

  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    // 5 AnimationController, moi cai lo 1 hieu ung rieng

    // 1. fade-in toan overlay
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    // 2. pulse glow nhap nhay lap vo han
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 3. shockwave: vong tron vang bung tu tam ra roi mo dan
    _shockwaveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _shockwaveAnim = Tween<double>(begin: 0, end: 300).animate(
      CurvedAnimation(parent: _shockwaveController, curve: Curves.easeOut),
    );
    _shockwaveOpacity = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _shockwaveController, curve: Curves.easeIn),
    );

    // 4. 60 hat sang ban ra tu phia
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _generateParticles();

    // 5. chu "LEVEL UP!" zoom vao voi hieu ung nay (elasticOut)
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _textScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.elasticOut),
    );
    _textOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    // chuoi animation: fade-in truoc => shockwave + particles => text cuoi cung
    _fadeController.forward().then((_) {
      _shockwaveController.forward();
      _particleController.forward();
      Future.delayed(const Duration(milliseconds: 300), () {
        _textController.forward();
      });
    });
  }

  // tao 60 hat sang voi thong so ngau nhien
  void _generateParticles() {
    final colors = [
      SystemColors.goldYellow,
      SystemColors.neonCyan,
      SystemColors.white,
      SystemColors.phase5Glow,
      SystemColors.warning,
    ];

    for (int i = 0; i < 60; i++) {
      _particles.add(_Particle(
        angle: _random.nextDouble() * 2 * pi,
        speed: 80 + _random.nextDouble() * 200,
        size: 2 + _random.nextDouble() * 5,
        color: colors[_random.nextInt(colors.length)],
        delay: _random.nextDouble() * 0.3,
      ));
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _shockwaveController.dispose();
    _particleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final center = Offset(size.width / 2, size.height * 0.38);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _fadeAnim,
        _pulseAnim,
        _shockwaveAnim,
        _particleController,
        _textScale,
      ]),
      builder: (context, child) {
        return Stack(
          children: [
            // === LAYER 1: Dark overlay ===
            Positioned.fill(
              child: GestureDetector(
                onTap: widget.onDismiss,
                child: Container(
                  color: SystemColors.black.withValues(alpha: 0.85 * _fadeAnim.value),
                ),
              ),
            ),

            // === LAYER 2: Shockwave ring ===
            if (_shockwaveController.isAnimating || _shockwaveController.isCompleted)
              Positioned(
                left: center.dx - _shockwaveAnim.value,
                top: center.dy - _shockwaveAnim.value,
                child: Container(
                  width: _shockwaveAnim.value * 2,
                  height: _shockwaveAnim.value * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: SystemColors.goldYellow.withValues(
                        alpha: _shockwaveOpacity.value * 0.6,
                      ),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: SystemColors.goldYellow.withValues(
                          alpha: _shockwaveOpacity.value * 0.3,
                        ),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),

            // === LAYER 3: Particles ===
            ..._particles.map((p) {
              final progress = (_particleController.value - p.delay).clamp(0.0, 1.0);
              final x = center.dx + cos(p.angle) * p.speed * progress;
              final y = center.dy + sin(p.angle) * p.speed * progress;
              final opacity = (1 - progress).clamp(0.0, 1.0);

              return Positioned(
                left: x - p.size / 2,
                top: y - p.size / 2,
                child: Opacity(
                  opacity: opacity * _fadeAnim.value,
                  child: Container(
                    width: p.size,
                    height: p.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.color,
                      boxShadow: [
                        BoxShadow(color: p.color, blurRadius: p.size * 2),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // === LAYER 4: Lottie Animation ===
            Positioned.fill(
              child: Opacity(
                opacity: _fadeAnim.value,
                child: IgnorePointer(
                  child: Lottie.asset(
                    'assets/lottie/e2780c4c-117d-11ee-b99c-0bf16109d608.json',
                    fit: BoxFit.cover,
                    repeat: false,
                    frameRate: const FrameRate(30),
                    renderCache: RenderCache.raster,
                  ),
                ),
              ),
            ),

            // === LAYER 5: Center content (text + stats) ===
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: _textOpacity.value,
                  child: Transform.scale(
                    scale: _textScale.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Glow circle behind
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                SystemColors.goldYellow.withValues(alpha: 0.4 * _pulseAnim.value),
                                SystemColors.goldYellow.withValues(alpha: 0),
                              ],
                            ),
                          ),
                          child: const Center(
                            child: Icon(Icons.arrow_upward_rounded,
                              color: SystemColors.goldYellow, size: 60),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // LEVEL UP text
                        Text(
                          'LEVEL UP!',
                          style: TextStyle(
                            color: SystemColors.goldYellow,
                            fontSize: 42,
                            fontFamily: 'SVN-Agency',
                            fontWeight: FontWeight.bold,
                            letterSpacing: 6,
                            decoration: TextDecoration.none,
                            shadows: [
                              Shadow(
                                color: SystemColors.goldYellow.withValues(alpha: _pulseAnim.value),
                                blurRadius: 20,
                              ),
                              Shadow(
                                color: SystemColors.goldYellow.withValues(alpha: _pulseAnim.value * 0.5),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Level number
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: SystemColors.goldYellow.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                            color: SystemColors.goldYellow.withValues(alpha: 0.1),
                          ),
                          child: Text(
                            'LEVEL ${widget.userStats['level']}',
                            style: const TextStyle(
                              color: SystemColors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Stats
                        _buildStatRow('MAX HP', widget.userStats['hp_max'], SystemColors.hpRed),
                        const SizedBox(height: 10),
                        _buildStatRow('MAX ENERGY', widget.userStats['energy_max'], SystemColors.neonCyan),

                        const SizedBox(height: 40),

                        // Dismiss button
                        GestureDetector(
                          onTap: widget.onDismiss,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: LinearGradient(
                                colors: [
                                  SystemColors.goldYellow,
                                  SystemColors.goldYellow.withValues(alpha: 0.7),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: SystemColors.goldYellow.withValues(alpha: 0.5 * _pulseAnim.value),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Text(
                              'AWESOME!',
                              style: TextStyle(
                                color: SystemColors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatRow(String label, dynamic value, Color color) {
    return Container(
      width: 220,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
            color: color, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1,
            decoration: TextDecoration.none)),
          Row(
            children: [
              Icon(Icons.arrow_upward, color: color, size: 16),
              const SizedBox(width: 4),
              Text('$value', style: TextStyle(
                color: SystemColors.white, fontSize: 20, fontWeight: FontWeight.bold,
                decoration: TextDecoration.none,
                shadows: [Shadow(color: color, blurRadius: 8)],
              )),
            ],
          ),
        ],
      ),
    );
  }
}

/// Particle data class
class _Particle {
  final double angle;
  final double speed;
  final double size;
  final Color color;
  final double delay;

  _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
    required this.delay,
  });
}

void showLevelUpOverlay(BuildContext context, Map<String, dynamic> userStats) {
  late OverlayEntry overlayEntry;

  overlayEntry = OverlayEntry(
    builder: (context) => LevelUpOverlay(
      userStats: userStats,
      onDismiss: () => overlayEntry.remove(),
    ),
  );

  Overlay.of(context).insert(overlayEntry);

  // tu dong sau 6 giay neu user ko bam
  Future.delayed(const Duration(seconds: 6), () {
    if (overlayEntry.mounted) {
      overlayEntry.remove();
    }
  });
}
