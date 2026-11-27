import 'dart:ui';

import 'package:flutter/material.dart';

import 'main_shell.dart';

class LoadingScreen extends StatefulWidget {
  final Widget Function()? nextBuilder;
  final Duration duration;

  const LoadingScreen({
    super.key,
    this.nextBuilder,
    this.duration = const Duration(milliseconds: 2200),
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  bool _isDarkMode = true;
  Offset _pointerOffset = Offset.zero;
  bool _navigated = false;

  late final AnimationController _pulseController;
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _progressController =
        AnimationController(vsync: this, duration: widget.duration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              _goNext();
            }
          });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _progressController.forward();
      }
    });
  }

  void _goNext() {
    if (!mounted || _navigated) return;
    _navigated = true;

    final Widget destination = widget.nextBuilder != null
        ? widget.nextBuilder!()
        : const MainShell();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => destination,
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 420),
      ),
    );
  }

  void _updatePointer(Offset localPos, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final nx = ((localPos.dx / size.width) - 0.5) * 2;
    final ny = ((localPos.dy / size.height) - 0.5) * 2;
    setState(() {
      _pointerOffset = Offset(nx * -12.0, ny * -12.0);
    });
  }

  void _resetPointer() {
    if (_pointerOffset != Offset.zero) {
      setState(() => _pointerOffset = Offset.zero);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDarkMode;
    final bgColors = isDark
        ? const [Color(0xFF0A0D11), Color(0xFF141B24), Color(0xFF0E1216)]
        : const [Color(0xFFFFFFFF), Color(0xFFE9EFF7), Color(0xFFF5F7FA)];
    final textPrimary = isDark ? Colors.white : const Color(0xFF12161C);
    final textSecondary = isDark ? Colors.white60 : const Color(0xFF526071);
    final accent = isDark ? Colors.amber : const Color(0xFFD97706);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0A0D11)
          : const Color(0xFFF5F7FA),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);

          return MouseRegion(
            onHover: (event) => _updatePointer(event.localPosition, size),
            onExit: (_) => _resetPointer(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bgColors,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Lapisan Parallax Orb 1 (Kiri Atas)
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, __) {
                      final pulse = _pulseController.value;
                      return Transform.translate(
                        offset: Offset(
                          _pointerOffset.dx * 1.4 - 40 + (pulse * 12),
                          _pointerOffset.dy * 1.4 - 50 + (pulse * 10),
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            width: 240,
                            height: 240,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent.withValues(
                                alpha: isDark ? 0.14 : 0.18,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Lapisan Parallax Orb 2 (Kanan Bawah)
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, __) {
                      final pulse = _pulseController.value;
                      return Transform.translate(
                        offset: Offset(
                          _pointerOffset.dx * -1.2 + 50 - (pulse * 10),
                          _pointerOffset.dy * -1.2 + 60 - (pulse * 12),
                        ),
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (isDark ? Colors.blueGrey : Colors.white)
                                  .withValues(alpha: isDark ? 0.16 : 0.65),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Tombol ganti tema Hitam / Putih di pojok kanan atas
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _isDarkMode = !_isDarkMode),
                          child: _GlassCard(
                            isDark: isDark,
                            borderRadius: 24,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isDark
                                      ? Icons.light_mode_rounded
                                      : Icons.dark_mode_rounded,
                                  size: 16,
                                  color: accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isDark ? 'Hitam' : 'Putih',
                                  style: TextStyle(
                                    color: textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Kartu utama Liquid Glass di tengah
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Transform.translate(
                        offset: Offset(
                          _pointerOffset.dx * 0.5,
                          _pointerOffset.dy * 0.5,
                        ),
                        child: _GlassCard(
                          isDark: isDark,
                          borderRadius: 28,
                          padding: const EdgeInsets.fromLTRB(28, 34, 28, 30),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedBuilder(
                                animation: _pulseController,
                                builder: (_, __) {
                                  final scale =
                                      1.0 + (_pulseController.value * 0.06);
                                  return Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      width: 76,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: accent.withValues(alpha: 0.15),
                                        border: Border.all(
                                          color: accent.withValues(alpha: 0.45),
                                          width: 1.4,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.live_tv_rounded,
                                        size: 38,
                                        color: accent,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'TV Shows',
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Menyiapkan katalog & watchlist...',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 26),
                              AnimatedBuilder(
                                animation: _progressController,
                                builder: (_, __) {
                                  final value = _progressController.value;
                                  final percent = (value * 100).round();
                                  return Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: LinearProgressIndicator(
                                          value: value,
                                          minHeight: 6,
                                          backgroundColor: isDark
                                              ? Colors.white.withValues(
                                                  alpha: 0.1,
                                                )
                                              : Colors.black.withValues(
                                                  alpha: 0.08,
                                                ),
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                accent,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '$percent%',
                                        style: TextStyle(
                                          color: accent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const _GlassCard({
    required this.child,
    required this.isDark,
    this.borderRadius = 24,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final tint = isDark ? const Color(0xFF1A212B) : Colors.white;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      Colors.white.withValues(alpha: 0.14),
                      tint.withValues(alpha: 0.68),
                      Colors.black.withValues(alpha: 0.55),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.94),
                      tint.withValues(alpha: 0.82),
                      const Color(0xFFE6ECF5).withValues(alpha: 0.78),
                    ],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.08),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.4)
                    : Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
