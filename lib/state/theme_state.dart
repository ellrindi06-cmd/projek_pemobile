
import 'package:flutter/material.dart';

import '../storage/settings_storage.dart';

class ThemeState extends ChangeNotifier {
  ThemeState(this._storage);

  final SettingsStorage _storage;

  ThemeMode _mode = ThemeMode.light;

  // Mengambil tema yang sedang digunakan.
  ThemeMode get mode => _mode;

  ThemeMode get themeMode => _mode;

  // Mengecek apakah mode gelap aktif.
  bool get isDark => _mode == ThemeMode.dark;

  bool get isDarkMode => _mode == ThemeMode.dark;

  // Memuat tema yang tersimpan.
  Future<void> load() async {
    final dark = await _storage.getDarkMode();

    _mode = dark ? ThemeMode.dark : ThemeMode.light;

    notifyListeners();
  }

  // Mengubah sekaligus menyimpan tema.
  Future<void> setDark(bool value) async {
    final newMode = value ? ThemeMode.dark : ThemeMode.light;

    if (newMode == _mode) return;

    // Mengubah tema aplikasi.
    _mode = newMode;
    notifyListeners();

    // Menyimpan pilihan tema ke SharedPreferences.
    await _storage.setDarkMode(value);
  }

  // Mempertahankan kompatibilitas kode lama.
  Future<void> toggleTheme(bool value) async {
    await setDark(value);
  }
}