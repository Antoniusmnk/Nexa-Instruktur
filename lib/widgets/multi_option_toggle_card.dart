import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Kartu marun berisi daftar pilihan dengan toggle (sesuai desain Figma
/// "Pilih Bidang" & "Pilih Kategori"). Boleh memilih LEBIH DARI SATU.
class MultiOptionToggleCard extends StatelessWidget {
  final List<String> options;
  final Set<String> selected;

  /// Dipanggil saat satu baris/toggle ditekan: nama pilihan + nilai barunya.
  final void Function(String option, bool value) onChanged;

  const MultiOptionToggleCard({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            _Baris(
              label: options[i],
              aktif: selected.contains(options[i]),
              onChanged: (v) => onChanged(options[i], v),
            ),
            if (i != options.length - 1) const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }
}

/// Satu baris: pil abu muda, teks marun di kiri, toggle di kanan.
class _Baris extends StatelessWidget {
  final String label;
  final bool aktif;
  final ValueChanged<bool> onChanged;

  const _Baris({
    required this.label,
    required this.aktif,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!aktif),
      child: Container(
        height: 46,
        padding: const EdgeInsets.only(left: 15, right: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFEBEBEB),
          borderRadius: BorderRadius.circular(23),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            _Toggle(aktif: aktif),
          ],
        ),
      ),
    );
  }
}

/// Toggle seperti gambar desain: lintasan abu tua, bulatan putih.
/// Mati = bulatan di kiri. Menyala = bulatan di kanan, lintasan hijau.
class _Toggle extends StatelessWidget {
  final bool aktif;
  const _Toggle({required this.aktif});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 62,
      height: 26,
      padding: const EdgeInsets.all(3),
      alignment: aktif ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: aktif ? const Color(0xFF2EB85C) : const Color(0xFF5A5A5A),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: aktif ? const Color(0xFF23904A) : const Color(0xFF3F3F3F),
          width: 1,
        ),
      ),
      child: Container(
        width: 18,
        height: 18,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
