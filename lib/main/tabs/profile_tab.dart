import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/settings_service.dart';
import '../../../login_page.dart';
import 'profile/edit_profile_page.dart';
import 'profile/change_password_page.dart';
import 'profile/about_page.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  int _notificationOffsetMinutes = 60; // Default 1 hour

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadNotificationSettings();
  }

  Future<void> _loadUserData() async {
    final user = await _authService.getCurrentUser();
    if (mounted) {
      setState(() {
        _userData = user;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationOffsetMinutes =
          prefs.getInt('notification_offset_minutes') ?? 60;
    });
  }

  Future<void> _saveNotificationSettings(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_offset_minutes', minutes);
    setState(() {
      _notificationOffsetMinutes = minutes;
    });

    // Refresh notification schedules
    await NotificationService().scheduleOrderNotifications();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sazlamalar ýatda saklandy'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  void _showNotificationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text(
            'Bildiriş wagty',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRadioOption(60, '1 sagat öň'),
              _buildRadioOption(120, '2 sagat öň'),
              _buildRadioOption(1440, '1 gün öň'),
              _buildRadioOption(-1, 'Öçürilen'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Ýap', style: TextStyle(color: Colors.blue)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRadioOption(int value, String label) {
    return RadioListTile<int>(
      value: value,
      groupValue: _notificationOffsetMinutes,
      activeColor: Colors.blue,
      title: Text(
        label,
        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
      ),
      onChanged: (val) {
        if (val != null) {
          _saveNotificationSettings(val);
          Navigator.pop(context);
        }
      },
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text(
            'Dili Saýlaň',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'Türkmençe',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                onTap: () {
                  // SettingsService().updateLocale(const Locale('tk'));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dil üýtgedildi (Demo)')),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Русский',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                onTap: () {
                  // SettingsService().updateLocale(const Locale('ru'));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Язык изменен (Демо)')),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'English',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                onTap: () {
                  // SettingsService().updateLocale(const Locale('en'));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Language changed (Demo)')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text(
            'Tema',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.brightness_auto),
                title: Text(
                  'Ulgam (System)',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                onTap: () {
                  SettingsService().updateThemeMode(ThemeMode.system);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.light_mode),
                title: Text(
                  'Gündiz (Light)',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                onTap: () {
                  SettingsService().updateThemeMode(ThemeMode.light);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode),
                title: Text(
                  'Gije (Dark)',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                onTap: () {
                  SettingsService().updateThemeMode(ThemeMode.dark);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      );
    }

    // Force Dark Theme colors as requested
    const isDark = true;
    const textColor = Colors.white;
    const secondaryTextColor = Colors.white70;

    return Container(
      color: const Color(0xFF1D2733), // Force dark background
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Avatar
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 24),

            // Ulanyjy maglumatlary
            Text(
              _userData?['name'] ?? 'Ulanyjy',
              style: const TextStyle(
                color: textColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_userData?['phone'] != null) ...[
              const SizedBox(height: 4),
              Text(
                _userData!['phone'],
                style: const TextStyle(color: secondaryTextColor, fontSize: 14),
              ),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _userData?['role_name'] ?? 'Nätanyş rol',
                style: TextStyle(
                  color: Colors.blue.shade400,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Menu items
            _buildSectionHeader('Sazlamalar', isDark),
            _buildMenuItem(
              Icons.edit,
              'Profili Üýtgetmek',
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfilePage(userData: _userData!),
                  ),
                );
                if (result == true) {
                  _loadUserData(); // Refresh data
                }
              },
              isDark: isDark,
            ),
            _buildMenuItem(
              Icons.palette,
              'Tema',
              onTap: _showThemeDialog,
              isDark: isDark,
            ),
            _buildMenuItem(
              Icons.language,
              'Dil',
              onTap: _showLanguageDialog,
              isDark: isDark,
            ),
            _buildMenuItem(
              Icons.notifications,
              'Bildirişler',
              onTap: _showNotificationDialog,
              trailing: _getNotificationText(),
              isDark: isDark,
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('Howpsuzlyk', isDark),
            _buildMenuItem(
              Icons.vpn_key,
              'Paroly Çalyşmak',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ChangePasswordPage(userData: _userData!),
                  ),
                );
              },
              isDark: isDark,
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('Programma', isDark),
            _buildMenuItem(
              Icons.info_outline,
              'Programma Barada',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutPage()),
                );
              },
              isDark: isDark,
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text(
                  'Ulgamdan Çykmak',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade400,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title, {
    required VoidCallback onTap,
    String? trailing,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.1),
              ),
              borderRadius: BorderRadius.circular(12),
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isDark ? Colors.white70 : Colors.black54,
                  size: 22,
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Text(
                      trailing,
                      style: TextStyle(
                        color: Colors.blue.shade400,
                        fontSize: 14,
                      ),
                    ),
                  ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: isDark ? Colors.white30 : Colors.black26,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getNotificationText() {
    if (_notificationOffsetMinutes == -1) return 'Öçürilen';
    if (_notificationOffsetMinutes == 60) return '1 sagat';
    if (_notificationOffsetMinutes == 120) return '2 sagat';
    if (_notificationOffsetMinutes == 1440) return '1 gün';
    return '$_notificationOffsetMinutes min';
  }
}
