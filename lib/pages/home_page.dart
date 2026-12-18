import 'notes_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/theme_state.dart';
import '../models/user.dart';
import '../state/account_state.dart';
import '../utils/app_colors.dart';
import 'edit_profile_page.dart';
import 'history_page.dart';
import 'post_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Dialog konfirmasi keluar.
  Future<void> confirmLogout(BuildContext context) async {
    final account = context.read<AccountState>();

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Konfirmasi Keluar',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          content: const Text(
            'Apakah Anda ingin kembali ke halaman awal?',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Keluar',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
            ),
          ],
        );
      },
    );
   if (shouldLogout == true) { 
    await account.logout(); 
  } 
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil data pengguna dari Provider.
    final user = context.select<AccountState, User?>(
      (state) => state.currentUser,
    );

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;


    final cardColor = isDarkMode
        ? AppColors.darkSurface
        : const Color(0xFFFFF1E7);

    final textColor = isDarkMode
        ? AppColors.darkText
        : AppColors.text;

  
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Beranda',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          // Jumlah riwayat aktivitas.
          Selector<AccountState, int>(
            selector: (context, state) => state.activities.length,
            builder: (context, count, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.border,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.history,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$count',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Logo ITH.
          Padding(
            padding: const EdgeInsets.only(
              left: 4,
              right: 14,
            ),
            child: Image.asset(
              'assets/images/ith_orange.png',
              width: 34,
              height: 34,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.school,
                  size: 30,
                  color: AppColors.primary,
                );
              },
            ),
          ),
        ],
      ),

      // Drawer navigasi.
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: AppColors.primary,
              ),
              accountName: Text(
                user.name,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                ),
              ),
              accountEmail: Text(
                '${user.nim} | ${user.email}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                ),
              ),
            ),

            // Menu Home.
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text(
                'Home',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            // Menu Edit Profil.
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text(
                'Edit Profil',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfilePage(),
                  ),
                );
              },
            ),

            // Menu Riwayat Aktivitas.
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text(
                'Riwayat Aktivitas',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryPage(),
                  ),
                );
              },
            ),

            // Menu Data Cloud - Praktikum 8.
            ListTile(
              leading: const Icon(
                Icons.cloud_outlined,
                color: AppColors.primary,
              ),
              title: const Text(
                'Data Cloud',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              subtitle: const Text(
                'Data dari REST API',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                ),
              ),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PostsPage(),
                  ),
                );
              },
            ),
            ListTile( 
  leading: const Icon(Icons.sticky_note_2), 
  title: const Text('Catatan Cloud'), 
  onTap: () { 
    Navigator.pop(context); 
    Navigator.push( 
      context, 
      MaterialPageRoute(builder: (context) => const NotesPage()), 
    ); 
  }, 
), 

            const Divider(),

            // Pengaturan mode gelap.
            Consumer<ThemeState>(
              builder: (context, themeState, child) {
                return SwitchListTile(
                  secondary: Icon(
                    themeState.isDarkMode
                        ? Icons.dark_mode
                        : Icons.light_mode,
                  ),
                  title: const Text(
                    'Mode Gelap',
                    style: TextStyle(fontFamily: 'Poppins'),
                  ),
                  subtitle: Text(
                    themeState.isDarkMode
                        ? 'Mode Gelap Aktif'
                        : 'Mode Terang Aktif',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                    ),
                  ),
                  value: themeState.isDarkMode,
                  onChanged: (value) async {
                    await context
                        .read<ThemeState>()
                        .setDark(value);
                  },
                );
              },
            ),

            const Divider(),

            // Menu Pengaturan - Praktikum 10.
            ListTile(
              leading: const Icon(
                Icons.settings_outlined,
                color: AppColors.primary,
              ),
              title: const Text(
                'Pengaturan',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              subtitle: const Text(
                'Pengaturan aplikasi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                ),
              ),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsPage(),
                  ),
                );
              },
            ),

            const Divider(),

            // Menu Logout.
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
              title: const Text(
                'Keluar',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.red,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                confirmLogout(context);
              },
            ),
          ],
        ),
      ),

      // Konten halaman Beranda.
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24,
          ),
          children: [ 
            // HEADER SAPAAN MAHASISWA
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFFFDDB8),
                  child: Icon(
                    Icons.person,
                    size: 30,
                    color: Color(0xFF5A3A1A),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${user.name}!',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      Text(
                        user.role,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // KARTU INFORMASI PROFIL
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDarkMode ? 0.15 : 0.08,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _ProfileInfo(
                    icon: Icons.person,
                    label: 'NIM',
                    value: user.nim,
                    color: textColor,
                  ),
                  const Divider(height: 1),
                  _ProfileInfo(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email.isNotEmpty
                        ? user.email
                        : 'Belum diisi',
                    color: textColor,
                  ),
                  const Divider(height: 1),
                  _ProfileInfo(
                    icon: Icons.cake_outlined,
                    label: 'Usia',
                    value:
                        '${user.age} tahun (${user.age >= 18 ? 'Dewasa' : 'Remaja'})',
                    color: textColor,
                  ),
                  const Divider(height: 1),
                  _ProfileInfo(
                    icon: Icons.phone_outlined,
                    label: 'Telepon',
                    value: 'Belum diisi',
                    color: textColor,
                  ),
                  const Divider(height: 1),
                  _ProfileInfo(
                    icon: Icons.verified_user_outlined,
                    label: 'Status',
                    value: 'Profil belum lengkap',
                    color: textColor,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tombol Edit Profil.
            SizedBox(
              height: 44,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.edit, size: 16),
                label: const Text(
                  'Edit Profil',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfilePage(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF5A3A1A),
                  backgroundColor: cardColor,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget informasi profil.
class _ProfileInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ProfileInfo({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}