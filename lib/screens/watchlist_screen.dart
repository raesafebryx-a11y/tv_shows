import 'package:flutter/material.dart';
import '../models/saved_series_model.dart';
import '../services/watchlist_service.dart';

class WatchlistTabScreen extends StatelessWidget {
  const WatchlistTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = WatchlistService.categories;
    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Watchlist Saya'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: Colors.amber,
            unselectedLabelColor: Colors.grey,
            tabs: categories.map((c) => Tab(text: c.name)).toList(),
          ),
        ),
        body: TabBarView(
          children: categories
              .map((cat) => WatchlistListview(categoryId: cat.id!))
              .toList(),
        ),
      ),
    );
  }
}

class WatchlistListview extends StatefulWidget {
  final int categoryId;

  const WatchlistListview({super.key, required this.categoryId});

  @override
  State<WatchlistListview> createState() => _WatchlistListviewState();
}

class _WatchlistListviewState extends State<WatchlistListview> {
  List<SavedSeries> _savedList = [];
  bool _isLoading = true;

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
      return const Center(child: CircularProgressIndicator(color: Colors.amber));
    }

    if (_savedList.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border, size: 60, color: Colors.grey),
            SizedBox(height: 12),
            Text('Belum ada serial tersimpan.',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _savedList.length,
      itemBuilder: (context, index) {
        final item = _savedList[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(item.poster,
                  width: 50, height: 70, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, size: 40)),
            ),
            title: Text(item.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Terakhir: ${item.lastEpisode}',
                    style:
                        const TextStyle(color: Colors.amber, fontSize: 12)),
                Text('Ulasan: ${item.reviewNote}',
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () async {
                await WatchlistService.delete(item.showId);
                _fetchData();
              },
            ),
          ),
        );
      },
    );
  }
}
