import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/tv_show.dart';
import 'detail_screen.dart';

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

class HomeScreen extends StatelessWidget {
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final List<TvShow> shows;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onLoadMore;

  const HomeScreen({
    super.key,
    required this.isLoading,
    required this.shows,
    required this.onSearchChanged,
    this.isLoadingMore = false,
    this.hasMore = false,
    required this.onLoadMore,
  });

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
      description:
          'Kompilasi SpongeBob berbahasa Indonesia dari kanal Nickelodeon Bahasa.',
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
        backgroundColor: const Color(0xFF1E2228),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.workspace_premium, color: Colors.amber),
            SizedBox(width: 8),
            Text(
              'Konten Eksklusif VIP',
              style: TextStyle(color: Colors.white, fontSize: 18),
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
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              video.description,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Biaya Akses:',
                    style: TextStyle(color: Colors.white70),
                  ),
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
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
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
      backgroundColor: const Color(0xFF16191D),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.9,
        child: _VideoPreviewSheet(
          video: video,
          videoId: validVideoId,
          previewDuration: _previewDuration,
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
      appBar: AppBar(
        title: const Text('TV Shows'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari serial TV...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF1A1E22),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Bagian video pilihan
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Video Pilihan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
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
                        onTap: () => _handleVideoTap(context, video),
                      );
                    }, childCount: _customerVideos.length),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                    child: Text(
                      'Katalog Serial TV',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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
                    delegate: SliverChildBuilderDelegate((context, index) {
                      if (index == shows.length) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: isLoadingMore
                                ? const CircularProgressIndicator(
                                    color: Colors.amber,
                                  )
                                : OutlinedButton.icon(
                                    onPressed: onLoadMore,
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
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                          ),
                        );
                      }

                      final show = shows[index];
                      return _InteractiveShowCard(
                        show: show,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(show: show),
                            ),
                          );
                        },
                      );
                    }, childCount: shows.length + (hasMore ? 1 : 0)),
                  ),
                ),
              ],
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
    final itemRect = itemBox.localToGlobal(Offset.zero, ancestor: scrollableBox) &
        itemBox.size;

    final itemCenterY = itemRect.center.dy - scrollableRect.top;
    final normalizedPosition =
        ((itemCenterY / (viewportDimension == 0 ? 1 : viewportDimension)) - 0.5) *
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

  const _VideoPreviewSheet({
    required this.video,
    required this.videoId,
    required this.previewDuration,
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
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white70),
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
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            'Preview dibatasi ${widget.previewDuration.inMinutes} menit '
            '${widget.previewDuration.inSeconds % 60} detik.',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CustomerVideoCard extends StatelessWidget {
  final CustomerVideoItem video;
  final VoidCallback onTap;

  const _CustomerVideoCard({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF1E2228),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: video.isPremium
                  ? Colors.amber.withValues(alpha: 0.5)
                  : Colors.white12,
            ),
          ),
          clipBehavior: Clip.antiAlias,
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
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      video.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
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
  final VoidCallback onTap;

  const _InteractiveShowCard({required this.show, required this.onTap});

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
              color: const Color(0xFF1E2228),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isHovered ? Colors.amber : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _isHovered
                      ? Colors.black.withValues(alpha: 0.6)
                      : Colors.black.withValues(alpha: 0.2),
                  blurRadius: _isHovered ? 16 : 6,
                  offset: Offset(0, _isHovered ? 8 : 3),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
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
                        fallback: const Center(
                          child: Icon(Icons.broken_image, size: 40),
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
                  padding: const EdgeInsets.all(10.0),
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
                          color: _isHovered ? Colors.amber : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            widget.show.ratingAverage > 0
                                ? widget.show.ratingAverage.toString()
                                : 'N/A',
                            style: const TextStyle(fontSize: 12),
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
    );
  }
}