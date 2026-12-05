import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'finance_widgets.dart' show nexaText;
import 'tarik_dana_page.dart';
import 'transfer_methods.dart';
import 'transfer_widgets.dart';

/// "OVO Terhubung" (e-wallet) / "Rekening Tersimpan" (bank).
class TerhubungPage extends StatelessWidget {
  final TransferMethod method;
  const TerhubungPage({super.key, required this.method});

  @override
  Widget build(BuildContext context) {
    final account = TransferMethodStore.instance.accountOf(method.id);
    final bank = method.isBank;

    final title = bank ? 'Rekening Tersimpan' : '${method.name} Terhubung';
    final subtitle = bank
        ? 'Rekening Anda berhasil disimpan\ndan siap dipakai untuk penarikan.'
        : 'Akun ${method.name} Anda berhasil dihubungkan\ndan siap dipakai untuk penarikan.';
    final cardName = bank ? (account?.ownerName ?? method.name) : method.name;
    final cardSub = account?.masked(method) ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 120),
                    Container(
                      width: 100,
                      height: 100,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 5),
                      ),
                      child: const Icon(Icons.check_rounded,
                          size: 60, color: AppColors.primary),
                    ),
                    const SizedBox(height: 32),
                    Text(title,
                        textAlign: TextAlign.center,
                        style: nexaText(20, weight: FontWeight.w700, color: AppColors.primary)),
                    const SizedBox(height: 8),
                    Text(subtitle,
                        textAlign: TextAlign.center,
                        style: nexaText(13, color: const Color(0xFF6B6B6B), height: 1.5)),
                    const SizedBox(height: 40),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBEFEF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFEBD3D3)),
                      ),
                      child: Row(
                        children: [
                          MethodLogo(method: method, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(cardName,
                                    style: nexaText(14, weight: FontWeight.w700, height: 1.2)),
                                Text(cardSub,
                                    style: nexaText(12,
                                        color: const Color(0xFF6B6B6B), height: 1.2)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primary),
                            ),
                            child: Text('Terhubung',
                                style: nexaText(10,
                                    weight: FontWeight.w700, color: AppColors.primary)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                children: [
                  MaroonOutlineButton(
                    label: 'Lihat Semua Metode',
                    // Kembali ke halaman Metode Transfer.
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  MaroonButton(
                    label: 'Kembali ke Tarik Dana',
                    onPressed: () => Navigator.of(context).popUntil(
                      (r) => r.settings.name == TarikDanaPage.routeName || r.isFirst,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
