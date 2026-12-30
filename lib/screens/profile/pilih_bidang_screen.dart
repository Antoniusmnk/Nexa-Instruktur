import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../services/app_session.dart';
import '../../widgets/app_alert_dialog.dart';
import '../../widgets/curved_header.dart';
import '../../widgets/multi_option_toggle_card.dart';
import '../../widgets/primary_button.dart';
import 'pilih_kategori_screen.dart';

/// Daftar bidang (jenjang) yang bisa dipilih instruktur.
const List<String> kBidangOptions = ['SMK', 'SMA', 'SMP'];

/// "Pilih Bidang". Boleh memilih LEBIH DARI SATU.
/// Disimpan sebagai teks dipisah koma, contoh: "SMK, SMA".
///
///  * [onboarding] = true  -> dipakai setelah Konfirmasi Akun. Pilihan disimpan
///    ke akun lalu lanjut ke "Pilih Kategori".
///  * [onboarding] = false -> dibuka dari kolom Bidang di "Buat Profil".
///    Hasil dikembalikan lewat Navigator.pop(nilai).
class PilihBidangScreen extends StatefulWidget {
  final bool onboarding;
  final String? initial;
  const PilihBidangScreen({super.key, this.onboarding = false, this.initial});

  @override
  State<PilihBidangScreen> createState() => _PilihBidangScreenState();
}

class _PilihBidangScreenState extends State<PilihBidangScreen> {
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    final init = widget.initial ?? AppSession.instance.user?.field ?? '';
    for (final s in init.split(',')) {
      final t = s.trim();
      if (kBidangOptions.contains(t)) _selected.add(t);
    }
  }

  void _next() {
    if (_selected.isEmpty) {
      showFillWarningDialog(context,
          text: 'Harap Pilih Bidang\nTerlebih Dahulu!');
      return;
    }
    // urutan mengikuti daftar opsi
    final v = kBidangOptions.where(_selected.contains).join(', ');
    if (widget.onboarding) {
      AppSession.instance.saveField(v);
      // lanjut ke Pilih Kategori (mode onboarding -> disimpan ke akun)
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const PilihKategoriScreen(onboarding: true),
      ));
    } else {
      Navigator.of(context).pop(v);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const BackHeader(title: 'Pilih Bidang'),
          MultiOptionToggleCard(
            options: kBidangOptions,
            selected: _selected,
            onChanged: (o, v) => setState(() {
              if (v) {
                _selected.add(o);
              } else {
                _selected.remove(o);
              }
            }),
          ),
          const Spacer(),
          Padding(
            padding: EdgeInsets.fromLTRB(
                34, 0, 34, MediaQuery.of(context).padding.bottom + 40),
            child: PrimaryButton(
              label: 'Simpan dan Lanjutkan',
              height: 48,
              onPressed: _next,
            ),
          ),
        ],
      ),
    );
  }
}
