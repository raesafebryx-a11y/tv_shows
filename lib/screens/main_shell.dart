import 'package:flutter/material.dart';
import '../models/tv_show.dart';
import '../services/api_service.dart';
import '../pages/profile_page.dart';
import 'home_screen.dart';
import 'watchlist_screen.dart';
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  List<TvShow> _shows = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isSearching = false;
  String _searchQuery = '';
  int _currentPage = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadPage(0);
  }

  Future<void> _loadPage(int page) async {
    try {
      final shows = await ApiService.fetchShows(page: page);
      if (mounted) {
        setState(() {
          if (page == 0) {
            _shows = shows;
          } else {
            _shows.addAll(shows);
          }
          _currentPage = page;
          _hasMore = shows.length == 25; // TVmaze kirim < 25 jika sudah habis
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _isLoading = false; _isLoadingMore = false; });
    }
  }

  Future<void> _onSearchChanged(String val) async {
    setState(() => _searchQuery = val);

    if (val.trim().isEmpty) {
      // Kembali ke daftar normal
      setState(() { _isSearching = false; _isLoading = true; });
      _loadPage(0);
      return;
    }

    setState(() => _isSearching = true);
    try {
      final results = await ApiService.searchShows(val.trim());
      if (mounted) setState(() { _shows = results; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore || _isSearching) return;
    setState(() => _isLoadingMore = true);
    _loadPage(_currentPage + 1);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        isLoading: _isLoading,
        isLoadingMore: _isLoadingMore,
        hasMore: _hasMore && !_isSearching,
        shows: _shows,
        onSearchChanged: _onSearchChanged,
        onLoadMore: _loadMore,
      ),
      const WatchlistTabScreen(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF1A1E22),
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Jelajahi'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Watchlist'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

