import 'package:flutter/material.dart';
import '../widgets/nexa_keyboard.dart';
import 'finance_service.dart';
import 'finance_widgets.dart';
import 'metode_transfer_page.dart';
import 'pin_page.dart';
import 'transfer_methods.dart';
import 'transfer_widgets.dart';

class TarikDanaPage extends StatefulWidget {
  static const String routeName = '/tarik-dana';
  const TarikDanaPage({super.key});

  @override
  State<TarikDanaPage> createState() => _TarikDanaPageState();
}

class _TarikDanaPageState extends State<TarikDanaPage> {
  final _amountCtrl = TextEditingController();
  final _methods = TransferMethodStore.instance;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _proceed() {
    final raw = _amountCtrl.text.replaceAll('.', '').replaceAll(',', '').trim();
    final amt = int.tryParse(raw) ?? 0;

    if (amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nominal penarikan yang valid.')),
      );
      return;
    }

    if (amt + FinanceService.adminFee > FinanceService.instance.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saldo tidak mencukupi.')),
      );
      return;
    }

    final method = _methods.selected;
    final account = _methods.selectedAccount;
    if (account == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih metode transfer terlebih dahulu.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinPage(
          amount: amt,
          method: method.name.toUpperCase(),
          account: account.number,
        ),
      ),
    );
  }

  void _openMetodeTransfer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: MetodeTransferPage.routeName),
        builder: (_) => const MetodeTransferPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = FinanceService.instance;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: Listenable.merge([service, _methods]),
          builder: (context, _) {
            return Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Text('Tarik Dana', style: nexaText(20, weight: FontWeight.w700)),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card Saldo
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: NexaColors.maroon,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Saldo Tersedia',
                                  style: nexaText(13, color: Colors.white70)),
                              const SizedBox(height: 8),
                              Text(rp(service.balance),
                                  style: nexaText(28,
                                      weight: FontWeight.w700,
                                      color: Colors.white)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        Text('Input Nominal Penarikan',
                            style: nexaText(14, weight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        NexaKeyboardField(
                          controller: _amountCtrl,
                          numeric: true,
                          decoration: InputDecoration(
                            hintText: 'Rp 0',
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  const BorderSide(color: Colors.black26),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(
                              child: Text('Pilih Metode Transfer',
                                  style: nexaText(14, weight: FontWeight.w600)),
                            ),
                            InkWell(
                              onTap: _openMetodeTransfer,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Text('Lihat Semua',
                                    style: nexaText(12,
                                        color: const Color(0xFF8A8A8A))),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _openMetodeTransfer,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Row(
                              children: [
                                MethodLogo(method: _methods.selected, size: 48),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_methods.selected.name,
                                          style: nexaText(14,
                                              weight: FontWeight.w700)),
                                      Text(
                                          _methods.selectedAccount
                                                  ?.masked(_methods.selected) ??
                                              '',
                                          style: nexaText(13)),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFBDBDBD),
                                    border: Border.all(
                                        color: const Color(0xFF8A8A8A),
                                        width: 1.2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NexaColors.maroon,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _proceed,
                      child: Text('Konfirmasi Penarikan',
                          style: nexaText(15,
                              weight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}