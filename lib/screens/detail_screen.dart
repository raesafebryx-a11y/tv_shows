import 'package:flutter/material.dart';

import '../models/tv_show.dart';
import '../models/saved_series_model.dart';
import '../services/watchlist_service.dart';

class DetailScreen extends StatefulWidget {
  final TvShow show;

  const DetailScreen({super.key, required this.show});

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
    return Scaffold(
      appBar: AppBar(title: Text(widget.show.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.show.posterMedium,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, size: 100),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.show.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
              style: const TextStyle(color: Colors.grey),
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
              dropdownColor: const Color(0xFF1A1E22),
              items: WatchlistService.categories.map((cat) {
                return DropdownMenuItem<int>(
                  value: cat.id,
                  child: Text(cat.name),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedListId = val!),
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
          ],
        ),
      ),
    );
  }
}
