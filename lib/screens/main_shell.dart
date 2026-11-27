import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../pages/profile_page.dart';
import '../models/tv_show.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_panel.dart';
import 'detail_screen.dart';
import 'watchlist_screen.dart';

class CustomerVideoItem {
  final String id;
  final String customerName;
  final String showTitle;
  final String thumbnailUrl;
  final String duration;
  final bool isPremium;
  final String price;
  final String description;
  final String videoUrl;

  const CustomerVideoItem({
    required this.id,
    required this.customerName,
    required this.showTitle,
    required this.thumbnailUrl,
    required this.duration,
    required this.isPremium,
    this.price = 'Gratis',
    required this.description,
    this.videoUrl = '',
  });
}

class HomeScreen extends StatefulWidget {
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final bool isDarkMode;
  final List<TvShow> shows;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<bool> onDarkModeChanged;
  final VoidCallback onLoadMore;

  const HomeScreen({
    super.key,
    required this.isLoading,
    required this.shows,
    required this.isDarkMode,
    required this.onSearchChanged,
    required this.onDarkModeChanged,
    this.isLoadingMore = false,
    this.hasMore = false,
    required this.onLoadMore,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Duration _previewDuration = Duration(minutes: 2, seconds: 30);

  // Video pilihan gratis dan VIP yang diputar sebagai preview di aplikasi.
  static const List<CustomerVideoItem> _customerVideos = [
    CustomerVideoItem(
      id: 'v1',
      customerName: 'Nickelodeon Bahasa',
      showTitle: 'SpongeBob Bahasa Indonesia',
      thumbnailUrl: 'https://i.ytimg.com/vi/latubAUbE0U/hqdefault.jpg',
      duration: 'Preview 2:30',
      isPremium: false,
      description: 'Kompilasi SpongeBob berbahasa Indonesia dari kanal Nickelodeon Bahasa.',
      videoUrl: 'https://www.youtube.com/watch?v=latubAUbE0U',
    ),
    CustomerVideoItem(
      id: 'v2',
      customerName: 'Muse ID dub TV',
      showTitle: 'Maraton Doraemon Bahasa Indonesia',
      thumbnailUrl: 'https://i.ytimg.com/vi/emGF4ICCyos/hqdefault.jpg',
      duration: 'Preview 2:30',
      isPremium: true,
      price: 'Rp 15.000',
      description:
          'Maraton Doraemon berbahasa Indonesia dari kanal Muse ID dub TV.',
      videoUrl: 'https://www.youtube.com/watch?v=emGF4ICCyos',
    ),
    CustomerVideoItem(
      id: 'v3',
      customerName: 'Upin & Ipin TV',
      showTitle: 'Upin & Ipin Musim 19',
      thumbnailUrl: 'https://i.ytimg.com/vi/tbDXe85WrxY/hqdefault.jpg',
      duration: 'Preview 2:30',
      isPremium: false,
      description: 'Episode Upin & Ipin Musim 19 dari kanal Upin & Ipin TV.',
      videoUrl: 'https://www.youtube.com/watch?v=tbDXe85WrxY',
    ),
  ];

  bool get _isDarkBg => widget.isDarkMode;
  Color get _bgColor =>
      _isDarkBg ? const Color(0xFF0A0C0E) : const Color(0xFFF5F7FA);
  Color get _surfaceColor => _isDarkBg ? const Color(0xFF1A1E22) : Colors.white;
  Color get _cardColor => _isDarkBg ? const Color(0xFF1E2228) : Colors.white;
  Color get _textPrimary => _isDarkBg ? Colors.white : const Color(0xFF111418);
  Color get _textSecondary =>
      _isDarkBg ? Colors.white70 : const Color(0xFF4A5568);
  Color get _textMuted => _isDarkBg ? Colors.grey : const Color(0xFF718096);
  Color get _borderSubtle =>
      _isDarkBg ? Colors.white12 : Colors.black.withValues(alpha: 0.08);

  Future<void> _handleVideoTap(
    BuildContext context,
    CustomerVideoItem video,
  ) async {
    if (!video.isPremium) {
      await _playVideo(context, video);
      return;
    }

    final shouldPlay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.workspace_premium, color: Colors.amber),
            const SizedBox(width: 8),
            Text(
              'Konten Eksklusif VIP',
              style: TextStyle(color: _textPrimary, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              video.showTitle,
              style: const TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Oleh: ${video.customerName}',
              style: TextStyle(color: _textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              video.description,
              style: TextStyle(color: _textMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isDarkBg ? Colors.black26 : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Biaya Akses:', style: TextStyle(color: _textSecondary)),
                  Text(
                    video.price,
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: TextStyle(color: _textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(ctx, true);
            },
            child: const Text(
              'Tonton Preview 2:30',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (shouldPlay == true && context.mounted) {
      await _playVideo(context, video);
    }
  }

  Future<void> _playVideo(BuildContext context, CustomerVideoItem video) async {
    final videoUri = Uri.tryParse(video.videoUrl.trim());
    String? videoId;
    if (videoUri != null) {
      final host = videoUri.host.toLowerCase();
      if (host == 'youtu.be' && videoUri.pathSegments.isNotEmpty) {
        videoId = videoUri.pathSegments.first;
      } else if (host == 'youtube.com' || host.endsWith('.youtube.com')) {
        videoId = videoUri.queryParameters['v'];
      }
    }
    final validVideoId = videoId;
    if (validVideoId == null || validVideoId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan YouTube tidak valid.')),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceColor,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.9,
        child: _VideoPreviewSheet(
          video: video,
          videoId: validVideoId,
          previewDuration: _previewDuration,
          isDarkBg: _isDarkBg,
          textPrimary: _textPrimary,
          textSecondary: _textSecondary,
          textMuted: _textMuted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth > 900
        ? 5
        : screenWidth > 600
        ? 3
        : 2;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: LiquidGlassPanel(
          isDark: _isDarkBg,
          borderRadius: BorderRadius.zero,
          showShadow: false,
          child: const SizedBox.expand(),
        ),
        foregroundColor: _textPrimary,
        elevation: 0,
        title: Text(
          'TV Shows',
          style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              onPressed: () => widget.onDarkModeChanged(!_isDarkBg),
              backgroundColor: _isDarkBg
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
              side: BorderSide(color: _borderSubtle),
              avatar: Icon(
                _isDarkBg ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                size: 16,
                color: Colors.amber,
              ),
              label: Text(
                _isDarkBg ? 'Latar Hitam' : 'Latar Putih',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: LiquidGlassPanel(
              isDark: _isDarkBg,
              borderRadius: BorderRadius.circular(14),
              showShadow: false,
              child: TextField(
                onChanged: widget.onSearchChanged,
                style: TextStyle(color: _textPrimary),
                decoration: InputDecoration(
                  hintText: 'Cari serial TV...',
                  hintStyle: TextStyle(color: _textMuted),
                  prefixIcon: Icon(Icons.search, color: _textMuted),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ),
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _isDarkBg
                ? const [
                    Color(0xFF080D13),
                    Color(0xFF14202D),
                    Color(0xFF0B1016),
                  ]
                : const [
                    Color(0xFFE7EDF5),
                    Color(0xFFF8FAFC),
                    Color(0xFFDFE8F2),
                  ],
          ),
        ),
        child: widget.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.amber),
              )
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Bagian video pilihan
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Video Pilihan',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                          const Text(
                            'Preview 2:30 • Gratis & VIP',
                            style: TextStyle(fontSize: 12, color: Colors.amber),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 1.05,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final video = _customerVideos[index];
                        return _CustomerVideoCard(
                          video: video,
                          textPrimary: _textPrimary,
                          textMuted: _textMuted,
                          isDarkBg: _isDarkBg,
                          onTap: () => _handleVideoTap(context, video),
                        );
                      }, childCount: _customerVideos.length),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Text(
                        'Katalog Serial TV',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                  ),

                  // Bagian Grid Katalog Serial TV dengan efek Parallax
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.65,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index == widget.shows.length) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: widget.isLoadingMore
                                    ? const CircularProgressIndicator(
                                        color: Colors.amber,
                                      )
                                    : OutlinedButton.icon(
                                        onPressed: widget.onLoadMore,
                                        icon: const Icon(
                                          Icons.expand_more,
                                          color: Colors.amber,
                                        ),
                                        label: const Text(
                                          'Muat lebih banyak',
                                          style: TextStyle(color: Colors.amber),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: Colors.amber,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                            );
                          }

                          final show = widget.shows[index];
                          return _InteractiveShowCard(
                            show: show,
                            textPrimary: _textPrimary,
                            textSecondary: _textSecondary,
                            textMuted: _textMuted,
                            isDarkBg: _isDarkBg,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(
                                    show: show,
                                    isDarkMode: _isDarkBg,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        childCount:
                            widget.shows.length + (widget.hasMore ? 1 : 0),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Widget pembungkus gambar dengan efek Parallax vertikal saat scroll + pergeseran halus saat hover/drag
class _ParallaxMedia extends StatefulWidget {
  final String imageUrl;
  final double parallaxFactor;
  final Widget fallback;

  const _ParallaxMedia({
    required this.imageUrl,
    this.parallaxFactor = 0.22,
    required this.fallback,
  });

  @override
  State<_ParallaxMedia> createState() => _ParallaxMediaState();
}

class _ParallaxMediaState extends State<_ParallaxMedia> {
  final GlobalKey _imageKey = GlobalKey();
  Offset _pointerOffset = Offset.zero;

  void _updatePointer(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final nx = ((localPosition.dx / size.width) - 0.5) * 2; // -1..1
    final ny = ((localPosition.dy / size.height) - 0.5) * 2; // -1..1
    setState(() {
      _pointerOffset = Offset(nx * -8.0, ny * -8.0);
    });
  }

  void _resetPointer() {
    if (_pointerOffset != Offset.zero) {
      setState(() => _pointerOffset = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          onHover: (event) => _updatePointer(
            event.localPosition,
            Size(constraints.maxWidth, constraints.maxHeight),
          ),
          onExit: (_) => _resetPointer(),
          child: Flow(
            delegate: _ParallaxFlowDelegate(
              scrollable: Scrollable.of(context),
              itemContext: context,
              imageKey: _imageKey,
              parallaxFactor: widget.parallaxFactor,
              extraOffset: _pointerOffset,
            ),
            children: [
              Transform.scale(
                scale: 1.24,
                child: Image.network(
                  widget.imageUrl,
                  key: _imageKey,
                  fit: BoxFit.cover,
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  errorBuilder: (_, __, ___) => widget.fallback,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ParallaxFlowDelegate extends FlowDelegate {
  final ScrollableState scrollable;
  final BuildContext itemContext;
  final GlobalKey imageKey;
  final double parallaxFactor;
  final Offset extraOffset;

  _ParallaxFlowDelegate({
    required this.scrollable,
    required this.itemContext,
    required this.imageKey,
    required this.parallaxFactor,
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
    final normalizedPosition =
        ((itemCenterY / (viewportDimension == 0 ? 1 : viewportDimension)) -
            0.5) *
        2.0;

    final maxShift = itemRect.height * parallaxFactor;
    final dy = (normalizedPosition * maxShift).clamp(-maxShift, maxShift);

    final transform = Matrix4.identity()
      ..translate(extraOffset.dx, dy + extraOffset.dy);

    context.paintChild(0, transform: transform);
  }

  @override
  bool shouldRepaint(_ParallaxFlowDelegate oldDelegate) {
    return scrollable != oldDelegate.scrollable ||
        parallaxFactor != oldDelegate.parallaxFactor ||
        extraOffset != oldDelegate.extraOffset;
  }
}

class _VideoPreviewSheet extends StatefulWidget {
  final CustomerVideoItem video;
  final String videoId;
  final Duration previewDuration;
  final bool isDarkBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  const _VideoPreviewSheet({
    required this.video,
    required this.videoId,
    required this.previewDuration,
    required this.isDarkBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  @override
  State<_VideoPreviewSheet> createState() => _VideoPreviewSheetState();
}

class _VideoPreviewSheetState extends State<_VideoPreviewSheet> {
  YoutubePlayerController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _controller = YoutubePlayerController.fromVideoId(
          videoId: widget.videoId,
          autoPlay: true,
          endSeconds: widget.previewDuration.inSeconds.toDouble(),
          params: const YoutubePlayerParams(
            interfaceLanguage: 'id',
            showControls: true,
            showFullscreenButton: false,
            strictRelatedVideos: true,
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  Widget _thumbnailOverlay({required bool loading, VoidCallback? onPlay}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          widget.video.thumbnailUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: Colors.black45),
        ),
        Container(color: Colors.black45),
        Center(
          child: loading
              ? const CircularProgressIndicator(color: Colors.amber)
              : IconButton(
                  onPressed: onPlay,
                  icon: const Icon(
                    Icons.play_circle_fill,
                    color: Colors.amber,
                    size: 56,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildPlayer() {
    final controller = _controller;
    if (controller == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _thumbnailOverlay(loading: true),
        ),
      );
    }

    return StreamBuilder<YoutubePlayerValue>(
      stream: controller.stream,
      initialData: controller.value,
      builder: (context, snapshot) {
        final value = snapshot.data;
        final state = value?.playerState ?? PlayerState.unknown;
        final showThumbnail =
            state == PlayerState.unknown ||
            state == PlayerState.unStarted ||
            state == PlayerState.cued;

        return AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                YoutubePlayer(controller: controller, aspectRatio: 16 / 9),
                if (showThumbnail)
                  _thumbnailOverlay(
                    loading: state != PlayerState.cued,
                    onPlay: controller.playVideo,
                  ),
                if (value?.hasError == true)
                  Container(
                    color: Colors.black87,
                    alignment: Alignment.center,
                    child: const Text(
                      'Video tidak dapat dimuat.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.video.showTitle,
                  style: TextStyle(
                    color: widget.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close, color: widget.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildPlayer(),
          const SizedBox(height: 12),
          Text(
            'Sumber: ${widget.video.customerName}',
            style: const TextStyle(color: Colors.amber, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            widget.video.description,
            style: TextStyle(color: widget.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            'Preview dibatasi ${widget.previewDuration.inMinutes} menit '
            '${widget.previewDuration.inSeconds % 60} detik.',
            style: TextStyle(color: widget.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CustomerVideoCard extends StatelessWidget {
  final CustomerVideoItem video;
  final Color textPrimary;
  final Color textMuted;
  final bool isDarkBg;
  final VoidCallback onTap;

  const _CustomerVideoCard({
    required this.video,
    required this.textPrimary,
    required this.textMuted,
    required this.isDarkBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: LiquidGlassPanel(
          isDark: isDarkBg,
          borderRadius: BorderRadius.circular(12),
          borderColor: video.isPremium
              ? Colors.amber.withValues(alpha: 0.58)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ParallaxMedia(
                      imageUrl: video.thumbnailUrl,
                      parallaxFactor: 0.18,
                      fallback: Container(
                        color: Colors.black26,
                        child: const Icon(
                          Icons.video_library,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                    Container(color: Colors.black.withValues(alpha: 0.25)),
                    Center(
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: video.isPremium
                            ? Colors.amber
                            : Colors.white,
                        child: Icon(
                          video.isPremium
                              ? Icons.lock
                              : Icons.play_arrow_rounded,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: video.isPremium ? Colors.amber : Colors.green,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          video.isPremium ? 'VIP • ${video.price}' : 'GRATIS',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          video.duration,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.showTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      video.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InteractiveShowCard extends StatefulWidget {
  final TvShow show;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final bool isDarkBg;
  final VoidCallback onTap;

  const _InteractiveShowCard({
    required this.show,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.isDarkBg,
    required this.onTap,
  });

  @override
  State<_InteractiveShowCard> createState() => _InteractiveShowCardState();
}

class _InteractiveShowCardState extends State<_InteractiveShowCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: _isHovered
                        ? (widget.isDarkBg ? 0.6 : 0.18)
                        : (widget.isDarkBg ? 0.2 : 0.06),
                  ),
                  blurRadius: _isHovered ? 16 : 6,
                  offset: Offset(0, _isHovered ? 8 : 3),
                ),
              ],
            ),
            child: LiquidGlassPanel(
              isDark: widget.isDarkBg,
              borderRadius: BorderRadius.circular(12),
              borderColor: _isHovered ? Colors.amber : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _ParallaxMedia(
                          imageUrl: widget.show.posterMedium,
                          parallaxFactor: 0.24,
                          fallback: Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 40,
                              color: widget.textMuted,
                            ),
                          ),
                        ),
                        AnimatedOpacity(
                          opacity: _isHovered ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.35),
                            child: const Center(
                              child: CircleAvatar(
                                backgroundColor: Colors.amber,
                                radius: 22,
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.black,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.show.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: _isHovered
                                ? Colors.amber
                                : widget.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 14,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.show.ratingAverage > 0
                                  ? widget.show.ratingAverage.toString()
                                  : 'N/A',
                              style: TextStyle(
                                fontSize: 12,
                                color: widget.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _isDarkMode = true;
  List<TvShow> _shows = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isSearching = false;
  int _currentPage = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadPage(0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPage(int page) async {
    try {
      final shows = await ApiService.fetchShows(page: page);
      if (!mounted) return;
      setState(() {
        if (page == 0) {
          _shows = shows;
        } else {
          _shows.addAll(shows);
        }
        _currentPage = page;
        _hasMore = shows.length == 25;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
      _showError('Gagal memuat serial: $error');
    }
  }

  Future<void> _onSearchChanged(String value) async {
    final query = value.trim();
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _isLoading = true;
      });
      await _loadPage(0);
      return;
    }

    setState(() {
      _isSearching = true;
      _isLoading = true;
    });
    try {
      final results = await ApiService.searchShows(query);
      if (!mounted) return;
      setState(() {
        _shows = results;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('Gagal mencari serial: $error');
    }
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore || _isSearching) return;
    setState(() => _isLoadingMore = true);
    _loadPage(_currentPage + 1);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          if (_currentIndex != index) {
            setState(() => _currentIndex = index);
          }
        },
        children: [
          HomeScreen(
            isLoading: _isLoading,
            isLoadingMore: _isLoadingMore,
            hasMore: _hasMore && !_isSearching,
            isDarkMode: _isDarkMode,
            shows: _shows,
            onSearchChanged: _onSearchChanged,
            onDarkModeChanged: (isDark) {
              setState(() => _isDarkMode = isDark);
            },
            onLoadMore: _loadMore,
          ),
          WatchlistTabScreen(isDarkMode: _isDarkMode),
          ProfilePage(isDarkMode: _isDarkMode),
        ],
      ),
      bottomNavigationBar: LiquidGlassPanel(
        isDark: _isDarkMode,
        borderRadius: BorderRadius.zero,
        showShadow: false,
        blur: 22,
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.amber,
          unselectedItemColor: _isDarkMode ? Colors.grey : Colors.black54,
          onTap: _onNavTap,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore_rounded),
              label: 'Jelajahi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_border_rounded),
              activeIcon: Icon(Icons.bookmark_rounded),
              label: 'Watchlist',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
