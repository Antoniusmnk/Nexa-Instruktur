import 'package:flutter/material.dart';
import '../../widgets/confirmation_view.dart';
import '../profile/pilih_bidang_screen.dart';

/// "Konfirmasi Sukses" - akun berhasil dibuat.
/// Alur: Konfirmasi Sukses -> Pilih Bidang -> Pilih Kategori -> Buat Profil.
class AccountConfirmedScreen extends StatelessWidget {
  const AccountConfirmedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ConfirmationView(
      message: 'Akun Anda Sekarang Telah Berhasil\ndibuat.',
      buttonLabel: 'Buat Profil',
      onPressed: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const PilihBidangScreen(onboarding: true),
        ),
      ),
    );
  }
}
