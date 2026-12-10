import 'package:flutter/material.dart';
import '../screens/profile/pilih_bidang_screen.dart';
import '../screens/profile/pilih_kategori_screen.dart';

/// Daftar nama route. Daftarkan di MaterialApp (lihat README).
class AppRoutes {
  static const loginLoading = '/login-loading';
  static const accountConfirmed = '/account-confirmed';
  static const createProfile = '/create-profile';
  static const pilihBidang = '/pilih-bidang';
  static const pilihKategori = '/pilih-kategori';
  static const profileConfirmed = '/profile-confirmed';

  // Halaman yang belum dibuat (Grup C). Ganti sesuai route Anda.
  static const home = '/home';

  /// Peta route siap pakai untuk ditambahkan ke `routes` di `MaterialApp`.
  static Map<String, WidgetBuilder> get profileRoutes => {
        pilihBidang: (context) => const PilihBidangScreen(onboarding: true),
        pilihKategori: (context) => const PilihKategoriScreen(onboarding: true),
      };
}