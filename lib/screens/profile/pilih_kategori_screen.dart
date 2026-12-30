import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../routes/app_routes.dart';
import '../../services/app_session.dart';
import '../../widgets/curved_header.dart';
import '../../widgets/app_alert_dialog.dart';
import '../../widgets/multi_option_toggle_card.dart';
import '../../widgets/primary_button.dart';

/// Daftar kategori materi yang bisa dipilih instruktur.
const List<String> kKategoriOptions = [
  'Microsoft Excel',
  'Microsoft Word',
  'Python',
  'Matematika',
  'B. Indonesia',
  'Ipa',
];

/// "Pilih Kategori". Boleh memilih LEBIH DARI SATU.
/// Disimpan sebagai teks dipisah koma, contoh: "Microsoft Excel, Python".
///
///  * [onboarding] = true  -> simpan ke akun lalu lanjut ke "Buat Profil".
///  * [onboarding] = false -> dibuka dari kolom Kategori di "Buat Profil";
///    hasil dikembalikan lewat Navigator.pop(nilai).
class PilihKategoriScreen extends StatefulWidget {
  final bool onboarding;
  final String? initial;
  const PilihKategoriScreen({super.key, this.onboarding = false, this.initial});

  @override
  State<PilihKategoriScreen> createState() => _PilihKategoriScreenState();
}

class _PilihKategoriScreenState extends State<PilihKategoriScreen> {
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    final init = widget.initial ?? AppSession.instance.user?.category ?? '';
    for (final s in init.split(',')) {
      final t = s.trim();
      if (kKategoriOptions.contains(t)) _selected.add(t);
    }
  }

  void _next() {
    if (_selected.isEmpty) {
      showFillWarningDialog(context,
          text: 'Harap Pilih Kategori\nTerlebih Dahulu!');
      return;
    }
    // urutan mengikuti daftar opsi
    final v = kKategoriOptions.where(_selected.contains).join(', ');
    if (widget.onboarding) {
      AppSession.instance.saveCategory(v);
      Navigator.of(context).pushNamed(AppRoutes.createProfile);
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
          const BackHeader(title: 'Pilih Kategori'),
          MultiOptionToggleCard(
            options: kKategoriOptions,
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
                34, 0, 34, MediaQuery.of(context).padding.bottom + 44),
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
