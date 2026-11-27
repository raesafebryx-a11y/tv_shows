import 'package:flutter/material.dart';

import '../models/saved_series_model.dart';
import '../services/watchlist_service.dart';
import '../widgets/liquid_glass_panel.dart';

class WatchlistTabScreen extends StatelessWidget {
  final bool isDarkMode;

  const WatchlistTabScreen({super.key, this.isDarkMode = true});

  @override
  Widget build(BuildContext context) {
    final categories = WatchlistService.categories;
    final backgroundColor = isDarkMode
        ? const Color(0xFF121619)
        : const Color(0xFFF5F7FA);
    final surfaceColor = isDarkMode ? const Color(0xFF1A1E22) : Colors.white;
    final foregroundColor = isDarkMode ? Colors.white : const Color(0xFF111418);
    final baseTheme = isDarkMode ? ThemeData.dark() : ThemeData.light();

    return Theme(
      data: baseTheme.copyWith(
        colorScheme: baseTheme.colorScheme.copyWith(
          primary: Colors.amber,
          secondary: Colors.amber,
          surface: surfaceColor,
          onSurface: foregroundColor,
        ),
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: AppBarTheme(
          backgroundColor: surfaceColor,
          foregroundColor: foregroundColor,
        ),
      ),
      child: DefaultTabController(
        length: categories.length,
        child: Scaffold(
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
            title: Text(
              'Watchlist Saya',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: foregroundColor,
              ),
            ),
            elevation: 0,
            centerTitle: true,
            bottom: TabBar(
              isScrollable: true,
              labelColor: Colors.amber,
              unselectedLabelColor: isDarkMode ? Colors.grey : Colors.black54,
              indicatorColor: Colors.amber,
              indicatorWeight: 3,
              tabs: categories.map((c) => Tab(text: c.name)).toList(),
            ),
          ),
          body: LiquidGlassBackground(
            isDark: isDarkMode,
            child: TabBarView(
              children: categories
                  .map(
                    (cat) => WatchlistListview(
                      categoryId: cat.id!,
                      isDarkMode: isDarkMode,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class WatchlistListview extends StatefulWidget {
  final int categoryId;
  final bool isDarkMode;

  const WatchlistListview({
    super.key,
    required this.categoryId,
    this.isDarkMode = true,
  });

  @override
  State<WatchlistListview> createState() => _WatchlistListviewState();
}

class _WatchlistListviewState extends State<WatchlistListview> {
  List<SavedSeries> _savedList = [];
  bool _isLoading = true;

  Color get _surfaceColor =>
      widget.isDarkMode ? const Color(0xFF1A1E22) : Colors.white;
  Color get _textPrimary =>
      widget.isDarkMode ? Colors.white : const Color(0xFF111418);
  Color get _textSecondary =>
      widget.isDarkMode ? Colors.grey.shade400 : const Color(0xFF4A5568);
  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final data = await WatchlistService.getByListId(widget.categoryId);
    if (mounted) {
      setState(() {
        _savedList = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.amber),
      );
    }

    if (_savedList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: LiquidGlassPanel(
            isDark: widget.isDarkMode,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _surfaceColor.withValues(alpha: 0.65),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bookmark_border_rounded,
                    size: 56,
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Belum ada serial tersimpan.',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Serial yang kamu simpan akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: _savedList.length,
      itemBuilder: (context, index) {
        final item = _savedList[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: LiquidGlassPanel(
            isDark: widget.isDarkMode,
            borderRadius: BorderRadius.circular(16),
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Poster Film dengan sudut melengkung
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    item.poster,
                    width: 65,
                    height: 90,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 65,
                      height: 90,
                      color: widget.isDarkMode
                          ? const Color(0xFF121619)
                          : const Color(0xFFE2E8F0),
                      child: const Icon(
                        Icons.broken_image,
                        size: 30,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Informasi Detail Watchlist
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Terakhir: ${item.lastEpisode}',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ulasan: ${item.reviewNote}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: _textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Tombol Hapus (Delete)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  onPressed: () async {
                    await WatchlistService.delete(item.showId);
                    _fetchData();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
