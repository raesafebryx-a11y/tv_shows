import 'package:flutter/material.dart';

import '../models/tv_show.dart';
import '../models/saved_series_model.dart';
import '../services/watchlist_service.dart';

class DetailScreen extends StatefulWidget {
  final TvShow show;
  final bool isDarkMode;

  const DetailScreen({super.key, required this.show, this.isDarkMode = true});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int _selectedListId = 1;
  final TextEditingController _episodeController = TextEditingController();
  final TextEditingController _reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  // Muat data existing dari SharedPreferences (cepat, tanpa lag)
  Future<void> _loadExisting() async {
    final existing = await WatchlistService.getByShowId(widget.show.id);
    if (existing != null && mounted) {
      setState(() {
        _selectedListId = existing.listId;
        _episodeController.text = existing.lastEpisode;
        _reviewController.text = existing.reviewNote;
      });
    }
  }

  Future<void> _save() async {
    final saved = SavedSeries(
      showId: widget.show.id,
      listId: _selectedListId,
      title: widget.show.name,
      poster: widget.show.posterMedium,
      lastEpisode: _episodeController.text.trim().isEmpty
          ? 'S01E01'
          : _episodeController.text.trim(),
      reviewNote: _reviewController.text.trim().isEmpty
          ? 'Belum ada ulasan.'
          : _reviewController.text.trim(),
    );

    await WatchlistService.save(saved);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berhasil disimpan ke Watchlist!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _episodeController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isDarkMode
        ? const Color(0xFF121619)
        : const Color(0xFFF5F7FA);
    final surfaceColor = widget.isDarkMode
        ? const Color(0xFF1A1E22)
        : Colors.white;
    final foregroundColor = widget.isDarkMode
        ? Colors.white
        : const Color(0xFF111418);
    final baseTheme = widget.isDarkMode ? ThemeData.dark() : ThemeData.light();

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
        inputDecorationTheme: InputDecorationTheme(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: widget.isDarkMode ? Colors.white24 : Colors.black26,
            ),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.amber, width: 1.5),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 60,
              backgroundColor: surfaceColor,
              foregroundColor: foregroundColor,
              title: Text(widget.show.name),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Center(
                    child: _ParallaxPosterCard(
                      imageUrl: widget.show.posterMedium,
                      width: 190,
                      height: 270,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.show.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Genre: ${widget.show.genres.join(', ')}'),
                  Text('Bahasa: ${widget.show.language}'),
                  Text('Status: ${widget.show.status}'),
                  Text('Rilis: ${widget.show.premiered}'),
                  const SizedBox(height: 12),
                  const Text(
                    'Sinopsis:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.show.summary,
                    style: TextStyle(
                      color: widget.isDarkMode ? Colors.grey : Colors.black54,
                    ),
                  ),
                  const Divider(height: 32),
                  const Text(
                    'Tambah ke Watchlist',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _selectedListId,
                    dropdownColor: surfaceColor,
                    items: WatchlistService.categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat.id,
                        child: Text(cat.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedListId = val);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Pilih Kategori',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _episodeController,
                    decoration: const InputDecoration(
                      labelText: 'Episode Terakhir (cth: S01E05)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _reviewController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Ulasan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _save,
                      child: const Text(
                        'Simpan ke Watchlist',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Poster dengan efek Parallax saat scroll + pergeseran halus saat hover/drag
class _ParallaxPosterCard extends StatefulWidget {
  final String imageUrl;
  final double width;
  final double height;

  const _ParallaxPosterCard({
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  State<_ParallaxPosterCard> createState() => _ParallaxPosterCardState();
}

class _ParallaxPosterCardState extends State<_ParallaxPosterCard> {
  Offset _pointerOffset = Offset.zero;

  void _updatePointer(Offset localPosition) {
    if (widget.width <= 0 || widget.height <= 0) return;
    final nx = ((localPosition.dx / widget.width) - 0.5) * 2;
    final ny = ((localPosition.dy / widget.height) - 0.5) * 2;
    setState(() {
      _pointerOffset = Offset(nx * -10.0, ny * -10.0);
    });
  }

  void _resetPointer() {
    if (_pointerOffset != Offset.zero) {
      setState(() => _pointerOffset = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) => _updatePointer(event.localPosition),
      onExit: (_) => _resetPointer(),
      child: GestureDetector(
        onPanUpdate: (details) => _updatePointer(details.localPosition),
        onPanEnd: (_) => _resetPointer(),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Flow(
            delegate: _DetailParallaxDelegate(
              scrollable: Scrollable.of(context),
              itemContext: context,
              extraOffset: _pointerOffset,
            ),
            children: [
              Transform.scale(
                scale: 1.24,
                child: Image.network(
                  widget.imageUrl,
                  width: widget.width,
                  height: widget.height,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    width: 190,
                    height: 270,
                    child: Center(child: Icon(Icons.broken_image, size: 80)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailParallaxDelegate extends FlowDelegate {
  final ScrollableState scrollable;
  final BuildContext itemContext;
  final Offset extraOffset;

  _DetailParallaxDelegate({
    required this.scrollable,
    required this.itemContext,
    required this.extraOffset,
  }) : super(repaint: scrollable.position);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    return BoxConstraints.tightFor(
      width: constraints.maxWidth,
      height: constraints.maxHeight,
    );
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final scrollableBox = scrollable.context.findRenderObject() as RenderBox?;
    final itemBox = itemContext.findRenderObject() as RenderBox?;
    if (scrollableBox == null || itemBox == null || !itemBox.attached) {
      context.paintChild(0, transform: Matrix4.identity());
      return;
    }

    final viewportDimension = scrollable.position.viewportDimension;
    final scrollableRect = Offset.zero & scrollableBox.size;
    final itemRect =
        itemBox.localToGlobal(Offset.zero, ancestor: scrollableBox) &
        itemBox.size;

    final itemCenterY = itemRect.center.dy - scrollableRect.top;
    final normalized =
        ((itemCenterY / (viewportDimension == 0 ? 1 : viewportDimension)) -
            0.5) *
        2.0;

    final maxShift = itemRect.height * 0.22;
    final dy = (normalized * maxShift).clamp(-maxShift, maxShift);

    final transform = Matrix4.identity()
      ..translate(extraOffset.dx, dy + extraOffset.dy);

    context.paintChild(0, transform: transform);
  }

  @override
  bool shouldRepaint(_DetailParallaxDelegate oldDelegate) {
    return scrollable != oldDelegate.scrollable ||
        extraOffset != oldDelegate.extraOffset;
  }
}
