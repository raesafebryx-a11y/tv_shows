import 'package:flutter/material.dart';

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

  const CustomerVideoItem({
    required this.id,
    required this.customerName,
    required this.showTitle,
    required this.thumbnailUrl,
    required this.duration,
    required this.isPremium,
    this.price = 'Gratis',
    required this.description,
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

  // Daftar video ulasan pelanggan yang lebih banyak (campuran Gratis dan Berbayar/VIP)
  static const List<CustomerVideoItem> _customerVideos = [
    CustomerVideoItem(
      id: 'v1',
      customerName: 'Rian Pratama',
      showTitle: 'Review Jujur: The Last of Us',
      thumbnailUrl: 'https://static.tvmaze.com/uploads/images/medium_landscape/444/1111710.jpg',
      duration: '04:15',
      isPremium: false,
      description:
          'Pembahasan lengkap tanpa spoiler tentang episode 1 sampai 3.',
    ),
    CustomerVideoItem(
      id: 'v2',
      customerName: 'Nadia Safitri',
      showTitle: 'Teori Rahasia & Ending Dark',
      thumbnailUrl: 'https://static.tvmaze.com/uploads/images/medium_landscape/137/344333.jpg',
      duration: '12:40',
      isPremium: true,
      price: 'Rp 15.000',
      description: 'Video eksklusif membedah garis waktu dan silsilah keluarga secara detail.',
    ),
    CustomerVideoItem(
      id: 'v3',
      customerName: 'Dimas Saputra',
      showTitle: 'Top 5 Serial Sci-Fi Wajib Tonton',
      thumbnailUrl: 'https://static.tvmaze.com/uploads/images/medium_landscape/204/510397.jpg',
      duration: '06:20',
      isPremium: false,
      description:
          'Rekomendasi serial bertema luar angkasa dan masa depan terbaik.',
    ),
    CustomerVideoItem(
      id: 'v4',
      customerName: 'Alya Putri',
      showTitle: 'Behind The Scene & Easter Eggs',
      thumbnailUrl: 'https://static.tvmaze.com/uploads/images/medium_landscape/421/1054822.jpg',
      duration: '18:05',
      isPremium: true,
      price: 'Rp 25.000',
      description:
          'Kumpulan detail tersembunyi yang jarang disadari penonton biasa.',
    ),
    CustomerVideoItem(
      id: 'v5',
      customerName: 'Budi Santoso',
      showTitle: 'Analisis Karakter Walter White',
      thumbnailUrl:
          'https://static.tvmaze.com/uploads/images/medium_landscape/0/240.jpg',
      duration: '09:50',
      isPremium: false,
      description:
          'Bagaimana transformasi psikologis terjadi dari guru kimia biasa.',
    ),
    CustomerVideoItem(
      id: 'v6',
      customerName: 'Siti Rahma',
      showTitle: 'Bedah Alur Cerita Succession',
      thumbnailUrl: 'https://static.tvmaze.com/uploads/images/medium_landscape/396/991753.jpg',
      duration: '14:20',
      isPremium: true,
      price: 'Rp 20.000',
      description: 'Strategi bisnis dan intrik keluarga konglomerat media paling ikonik.',
    ),
    CustomerVideoItem(
      id: 'v7',
      customerName: 'Kevin Wijaya',
      showTitle: 'Rekomendasi Anime & Live Action',
      thumbnailUrl: 'https://static.tvmaze.com/uploads/images/medium_landscape/457/1144023.jpg',
      duration: '07:30',
      isPremium: false,
      description: 'Perbandingan adaptasi serial yang sukses besar tahun ini.',
    ),
  ];

  void _handleVideoTap(BuildContext context, CustomerVideoItem video) {
    if (video.isPremium) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E2228),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
                  border: Border.all(
                    color: Colors.amber.withValues(alpha: 0.4),
                  ),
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
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                _openVideoPlayerModal(context, video, isUnlocked: true);
              },
              child: const Text(
                'Buka Akses Sekarang',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    } else {
      _openVideoPlayerModal(context, video, isUnlocked: false);
    }
  }

  void _openVideoPlayerModal(
    BuildContext context,
    CustomerVideoItem video, {
    required bool isUnlocked,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16191D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: video.isPremium ? Colors.amber : Colors.green,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isUnlocked ? 'VIP TERBUKA' : 'GRATIS',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: Colors.black45),
                    ),
                    Container(color: Colors.black45),
                    const Center(
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.amber,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 38,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 12,
                      right: 12,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.volume_up,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: 0.35,
                              backgroundColor: Colors.white24,
                              color: Colors.amber,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            video.duration,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              video.showTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Diunggah oleh ${video.customerName}',
              style: const TextStyle(color: Colors.amber, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Text(
              video.description,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
            const SizedBox(height: 20),
          ],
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
        title: const Text('Raesa TV Shows'),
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
              slivers: [
                // Bagian Video Ulasan Pelanggan Horizontal (Banyak Pilihan)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Video Ulasan Pelanggan',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Gratis & VIP',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.amber,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 165,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: _customerVideos.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final video = _customerVideos[index];
                            return _CustomerVideoCard(
                              video: video,
                              onTap: () => _handleVideoTap(context, video),
                            );
                          },
                        ),
                      ),
                      const Padding(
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
                    ],
                  ),
                ),

                // Bagian Grid Katalog Serial TV
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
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
          width: 230,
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
                    Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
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
                      Image.network(
                        widget.show.posterMedium,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => const Center(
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
