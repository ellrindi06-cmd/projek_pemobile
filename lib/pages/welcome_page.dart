
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'login_page.dart';
import 'register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  // Membuka halaman Login.
  void openLogin(BuildContext context) { 
  Navigator.push( 
    context, 
    MaterialPageRoute(builder: (context) => const LoginPage()), 
  ); 
} 
  

  void openRegister(BuildContext context) { 
  Navigator.push( 
    context, 
    MaterialPageRoute(builder: (context) => const RegisterPage()), 
  ); 
} 
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;


    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),

                  // Logo ITH.
                  Center(
                    child: Image.asset(
                      'assets/images/ith_orange.png',
                      height: screenWidth < 360 ? 100 : 130,
                      width: screenWidth < 360 ? 100 : 130,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.school_rounded,
                          size: 100,
                          color: AppColors.primary,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Judul aplikasi.
                  Text(
                    'Selamat Datang!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: screenWidth < 360 ? 25 : 30,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Nama aplikasi.
                  Text(
                    'Aplikasi Profil Mahasiswa',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins-semibold',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Deskripsi aplikasi.
                  Text(
                    'Kelola dan lihat informasi profil mahasiswa '
                    'dengan mudah melalui satu aplikasi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins-semibold',
                      fontSize: 14,
                      height: 1.7,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Tombol Masuk.
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                    key: const Key('welcome_login'),
                      onPressed: 
                          () => openLogin(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.primary.withValues(alpha: 0.5),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tombol Daftar.
                  SizedBox(
                    height: 54,
                    child: OutlinedButton(
                    key: const Key('welcome_register'),
                      onPressed: 
                          () => openRegister(context),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: colorScheme.surface,
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Daftar',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Copyright.
                  Text(
                    '© 2026 Aplikasi Profil Mahasiswa',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}