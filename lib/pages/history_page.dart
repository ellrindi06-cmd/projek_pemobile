
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../utils/app_colors.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final cardColor = isDarkMode
        ? AppColors.darkSurface
        : Colors.white;

    final textColor = isDarkMode
        ? AppColors.darkText
        : AppColors.text;

    final secondaryText = isDarkMode
        ? AppColors.darkSecondaryText
        : AppColors.secondaryText;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Riwayat Aktivitas',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: textColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Aktivitas Akun',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Daftar aktivitas yang dilakukan pada aplikasi.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: secondaryText,
                ),
              ),

              const SizedBox(height: 20),

              // Menampilkan perubahan data aktivitas Provider.
              Expanded(
                child: Consumer<AccountState>(
                  builder: (context, state, child) {
                    final activities = state.activities;

                    // Jika belum ada aktivitas.
                    if (activities.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 65,
                              color: secondaryText,
                            ),

                            const SizedBox(height: 12),

                            Text(
                              'Belum ada riwayat aktivitas.',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Jika terdapat aktivitas.
                    return ListView.separated(
                      itemCount: activities.length,

                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),

                      itemBuilder: (context, index) {
                        final activity = activities[index];

                        return Card(
                          color: cardColor,
                          elevation: 1,
                          shadowColor: Colors.black.withValues(
                            alpha: 0.05,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),

                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.12,
                              ),
                              child: const Icon(
                                Icons.history,
                                color: AppColors.primary,
                              ),
                            ),

                            title: Text(
                              activity,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: textColor,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Tombol kembali.
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text(
                  'Kembali ke Beranda',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  side: const BorderSide(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}