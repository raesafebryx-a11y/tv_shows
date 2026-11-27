import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../widgets/liquid_glass_panel.dart';
import 'about_screen.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final bool isDarkMode;

  const ProfilePage({super.key, this.isDarkMode = true});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _photoPath;
  Map<String, dynamic> _user = {};
  String _lastLogin = '-';
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;
  bool _isUpdatingPhoto = false;
  bool _isLoggingOut = false;

  Color get _backgroundColor =>
      widget.isDarkMode ? const Color(0xFF121619) : const Color(0xFFF5F7FA);
  Color get _surfaceColor =>
      widget.isDarkMode ? const Color(0xFF1A1E22) : Colors.white;
  Color get _elevatedSurfaceColor =>
      widget.isDarkMode ? const Color(0xFF1E2329) : const Color(0xFFE2E8F0);
  Color get _avatarSurfaceColor =>
      widget.isDarkMode ? const Color(0xFF2A323D) : const Color(0xFFCBD5E1);
  Color get _primaryTextColor =>
      widget.isDarkMode ? Colors.white : const Color(0xFF111418);
  Color get _secondaryTextColor =>
      widget.isDarkMode ? Colors.grey.shade400 : const Color(0xFF4A5568);
  Color get _borderColor => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.05)
      : Colors.black.withValues(alpha: 0.08);

  ThemeData get _profileTheme {
    final baseTheme = widget.isDarkMode ? ThemeData.dark() : ThemeData.light();
    return baseTheme.copyWith(
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: Colors.amber,
        secondary: Colors.amber,
        surface: _surfaceColor,
        onSurface: _primaryTextColor,
      ),
      scaffoldBackgroundColor: _backgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: _surfaceColor,
        foregroundColor: _primaryTextColor,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user') ?? '{}';
    final photo = prefs.getString('profile_photo');
    final lastLoginTime = prefs.getString('last_login_time');

    Map<String, dynamic> decoded = {};
    try {
      final raw = jsonDecode(userJson);
      if (raw is Map<String, dynamic>) {
        if (raw['name'] != null) {
          decoded = raw;
        } else if (raw['user'] is Map<String, dynamic>) {
          decoded = Map<String, dynamic>.from(raw['user'] as Map);
        } else if (raw['data'] is Map<String, dynamic>) {
          decoded = Map<String, dynamic>.from(raw['data'] as Map);
        } else {
          decoded = raw;
        }
      }
    } catch (_) {}

    String? validPhoto = (photo != null && photo.trim().isNotEmpty)
        ? photo
        : null;
    if (!kIsWeb && validPhoto != null) {
      final file = File(validPhoto);
      if (!await file.exists()) {
        validPhoto = null;
        await prefs.remove('profile_photo');
      }
    }

    if (mounted) {
      setState(() {
        _photoPath = validPhoto;
        _user = decoded;
        _lastLogin = (lastLoginTime != null && lastLoginTime.isNotEmpty)
            ? lastLoginTime
            : 'Baru saja';
        _isLoading = false;
      });
    }
  }

  Future<void> _removePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_photo');
    if (mounted) {
      setState(() => _photoPath = null);
    }
  }

  Future<void> _pickPhoto() async {
    if (_isUpdatingPhoto) return;

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _elevatedSurfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: widget.isDarkMode
                      ? Colors.grey[700]
                      : Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Foto Profil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _primaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: _avatarSurfaceColor,
                  child: Icon(Icons.photo_library, color: Colors.amber),
                ),
                title: Text(
                  'Pilih dari Galeri',
                  style: TextStyle(color: _primaryTextColor),
                ),
                onTap: () => Navigator.pop(ctx, 'gallery'),
              ),
              if (!kIsWeb)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _avatarSurfaceColor,
                    child: Icon(Icons.camera_alt, color: Colors.amber),
                  ),
                  title: Text(
                    'Ambil Foto Kamera',
                    style: TextStyle(color: _primaryTextColor),
                  ),
                  onTap: () => Navigator.pop(ctx, 'camera'),
                ),
              if (_photoPath != null)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _avatarSurfaceColor,
                    child: Icon(Icons.delete_outline, color: Colors.redAccent),
                  ),
                  title: const Text(
                    'Hapus Foto Profil',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () => Navigator.pop(ctx, 'remove'),
                ),
            ],
          ),
        ),
      ),
    );

    if (action == null) return;

    if (action == 'remove') {
      await _removePhoto();
      return;
    }

    final source = action == 'camera'
        ? ImageSource.camera
        : ImageSource.gallery;

    setState(() => _isUpdatingPhoto = true);
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (picked != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profile_photo', picked.path);
        if (mounted) {
          setState(() => _photoPath = picked.path);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih foto: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingPhoto = false);
      }
    }
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _elevatedSurfaceColor,
        title: Text('Keluar Akun', style: TextStyle(color: _primaryTextColor)),
        content: Text(
          'Apakah Anda yakin ingin keluar dari sesi ini?',
          style: TextStyle(color: _secondaryTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: TextStyle(color: _secondaryTextColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoggingOut = true);
    try {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoggingOut = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal keluar: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _openAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AboutScreen(isDarkMode: widget.isDarkMode),
      ),
    );
  }

  ImageProvider? get _avatarImage {
    final path = _photoPath;
    if (path == null || path.isEmpty) return null;
    if (kIsWeb) {
      return NetworkImage(path);
    }
    final file = File(path);
    if (!file.existsSync()) return null;
    return FileImage(file);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Theme(
        data: _profileTheme,
        child: Scaffold(
          backgroundColor: _backgroundColor,
          body: const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          ),
        ),
      );
    }

    final rawName = _user['name']?.toString().trim();
    final rawEmail = _user['email']?.toString().trim();
    final name = (rawName != null && rawName.isNotEmpty)
        ? rawName
        : (rawEmail != null && rawEmail.contains('@')
              ? rawEmail.split('@').first
              : 'Pengguna Aktif');
    final email = (rawEmail != null && rawEmail.isNotEmpty)
        ? rawEmail
        : 'email@domain.com';
    final avatar = _avatarImage;

    return Theme(
      data: _profileTheme,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          flexibleSpace: LiquidGlassPanel(
            isDark: widget.isDarkMode,
            borderRadius: BorderRadius.zero,
            showShadow: false,
            child: const SizedBox.expand(),
          ),
          title: const Text(
            'Profil Saya',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          elevation: 0,
          centerTitle: true,
        ),
        body: LiquidGlassBackground(
          isDark: widget.isDarkMode,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                // Bagian Header Foto Profil dengan Efek Glow & Badge Kamera
                Center(
                  child: LiquidGlassPanel(
                    isDark: widget.isDarkMode,
                    borderRadius: BorderRadius.circular(80),
                    padding: const EdgeInsets.all(12),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber.withOpacity(0.2),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: GestureDetector(
                            onTap: _isUpdatingPhoto ? null : _pickPhoto,
                            child: CircleAvatar(
                              radius: 58,
                              backgroundColor: _elevatedSurfaceColor,
                              backgroundImage: avatar,
                              onBackgroundImageError: avatar != null
                                  ? (_, __) {
                                      if (mounted)
                                        setState(() => _photoPath = null);
                                    }
                                  : null,
                              child: avatar == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.amber,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        if (_isUpdatingPhoto)
                          Positioned.fill(
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.amber,
                                  strokeWidth: 2.5,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: GestureDetector(
                            onTap: _isUpdatingPhoto ? null : _pickPhoto,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _backgroundColor,
                                  width: 3,
                                ),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _primaryTextColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(fontSize: 14, color: _secondaryTextColor),
                ),
                const SizedBox(height: 36),

                // Kartu Informasi Akun (Termasuk Riwayat Waktu Login)
                LiquidGlassPanel(
                  isDark: widget.isDarkMode,
                  borderRadius: BorderRadius.circular(16),
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _buildInfoTile(
                        icon: Icons.person_outline,
                        title: 'Nama Lengkap',
                        subtitle: name,
                      ),
                      Divider(height: 1, color: _borderColor, indent: 56),
                      _buildInfoTile(
                        icon: Icons.email_outlined,
                        title: 'Alamat Email',
                        subtitle: email,
                      ),
                      Divider(height: 1, color: _borderColor, indent: 56),
                      _buildInfoTile(
                        icon: Icons.access_time_rounded,
                        title: 'Login Terakhir',
                        subtitle: _lastLogin,
                      ),
                      Divider(height: 1, color: _borderColor, indent: 56),
                      _buildInfoTile(
                        icon: Icons.verified_user_outlined,
                        title: 'Status Akun',
                        subtitle: 'Terverifikasi (Aktif)',
                        isBadge: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LiquidGlassPanel(
                  isDark: widget.isDarkMode,
                  borderRadius: BorderRadius.circular(16),
                  padding: EdgeInsets.zero,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _openAbout,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: Colors.amber,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tentang Aplikasi',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: _primaryTextColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Informasi aplikasi dan fitur',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: _secondaryTextColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Tombol Keluar (Logout)
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: LiquidGlassPanel(
                    isDark: widget.isDarkMode,
                    borderRadius: BorderRadius.circular(14),
                    padding: EdgeInsets.zero,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(
                          color: Colors.redAccent,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _isLoggingOut ? null : _logout,
                      icon: _isLoggingOut
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.redAccent,
                              ),
                            )
                          : const Icon(Icons.logout),
                      label: Text(
                        _isLoggingOut ? 'Sedang Keluar...' : 'Keluar dari Akun',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    bool isBadge = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.amber, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: _secondaryTextColor),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _primaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          if (isBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
