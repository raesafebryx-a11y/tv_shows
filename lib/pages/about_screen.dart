import 'package:flutter/material.dart';

import '../widgets/liquid_glass_panel.dart';

class AboutScreen extends StatelessWidget {
  final bool isDarkMode;

  const AboutScreen({super.key, this.isDarkMode = true});

  @override
  Widget build(BuildContext context) {
    final primaryText = isDarkMode ? Colors.white : const Color(0xFF111418);
    final secondaryText = isDarkMode ? Colors.white70 : const Color(0xFF4A5568);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: LiquidGlassPanel(
          isDark: isDarkMode,
          borderRadius: BorderRadius.zero,
          showShadow: false,
          child: const SizedBox.expand(),
        ),
        title: Text('Tentang Aplikasi', style: TextStyle(color: primaryText)),
        centerTitle: true,
      ),
      body: LiquidGlassBackground(
        isDark: isDarkMode,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LiquidGlassPanel(
                  isDark: isDarkMode,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Icon(
                          Icons.live_tv_rounded,
                          color: Colors.amber,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'TV Shows Tracker',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Temukan serial TV, simpan tontonan favorit, dan catat progres menontonmu dalam satu aplikasi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: secondaryText, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LiquidGlassPanel(
                  isDark: isDarkMode,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Jelajahi katalog, kelola watchlist, dan pantau episode terakhir yang sudah ditonton.',
                          style: TextStyle(color: secondaryText, height: 1.4),
                        ),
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
