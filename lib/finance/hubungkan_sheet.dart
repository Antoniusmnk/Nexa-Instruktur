import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/colors.dart';
import '../widgets/nexa_keyboard.dart';
import 'finance_service.dart';
import 'finance_widgets.dart' show nexaText;
import 'terhubung_page.dart';
import 'transfer_methods.dart';
import 'transfer_widgets.dart';

/// Alur lengkap: buka sheet "Hubungkan ..." -> simpan -> halaman "Terhubung".
/// Dipakai untuk SEMUA metode (Dana, OVO, GoPay, ... BSI, dst).
Future<void> hubungkanMetode(BuildContext context, TransferMethod method) async {
  final navigator = Navigator.of(context);
  final owner = FinanceService.instance.accountName;

  final number = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: Colors.black54,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _HubungkanSheet(method: method, ownerName: owner),
  );

  if (number == null) return; // sheet ditutup tanpa menyimpan

  TransferMethodStore.instance.connect(method, number, owner);
  navigator.push(
    MaterialPageRoute(builder: (_) => TerhubungPage(method: method)),
  );
}

class _HubungkanSheet extends StatefulWidget {
  final TransferMethod method;
  final String ownerName;
  const _HubungkanSheet({required this.method, required this.ownerName});

  @override
  State<_HubungkanSheet> createState() => _HubungkanSheetState();
}

class _HubungkanSheetState extends State<_HubungkanSheet> {
  final _ctrl = TextEditingController();
  String? _error;
  bool _ownerFilled = false;

  TransferMethod get _m => widget.method;

  // E-wallet: 10-13 digit. Rekening bank: 10-16 digit.
  int get _minLen => 10;
  int get _maxLen => _m.isBank ? 16 : 13;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    setState(() {
      _error = null;
      // Simulasi "dicek": nama pemilik terisi otomatis bila nomor sudah lengkap.
      _ownerFilled = _m.isBank && v.length >= _minLen;
    });
  }

  void _submit() {
    final v = _ctrl.text.trim();
    if (v.length < _minLen) {
      setState(() => _error = _m.isBank
          ? 'Nomor rekening minimal $_minLen digit.'
          : 'Nomor ${_m.name} minimal $_minLen digit.');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(v);
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: nexaText(13, color: const Color(0xFF9A9A9A)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6D6D6),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text('Hubungkan ${_m.name}',
                  style: nexaText(18, weight: FontWeight.w700, color: AppColors.primary)),
              const SizedBox(height: 16),
              Row(
                children: [
                  MethodLogo(method: _m, size: 40),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_m.name, style: nexaText(14, weight: FontWeight.w700, height: 1.2)),
                      Text(_m.typeLabel,
                          style: nexaText(12, color: const Color(0xFF7A7A7A), height: 1.2)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(_m.numberLabel, style: nexaText(13, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              NexaKeyboardField(
                controller: _ctrl,
                numeric: true,
                style: nexaText(14),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_maxLen),
                ],
                onChanged: _onChanged,
                decoration: _decoration(
                    _m.isBank ? 'Masukkan nomor rekening' : '08xxxxxxxxxx'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(_error!, style: nexaText(11, color: const Color(0xFFD32F2F))),
              ],
              if (_m.isBank) ...[
                const SizedBox(height: 16),
                Text('Nama Pemilik', style: nexaText(13, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _ownerFilled ? widget.ownerName : 'Terisi otomatis',
                    style: nexaText(13,
                        color: _ownerFilled ? Colors.black : const Color(0xFF9A9A9A)),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                _m.isBank
                    ? 'Nama terisi otomatis setelah nomor rekening dicek.'
                    : 'Gunakan nomor yang terdaftar di aplikasi ${_m.name}.',
                style: nexaText(12, color: const Color(0xFF6B6B6B)),
              ),
              const SizedBox(height: 28),
              MaroonButton(
                label: _m.isBank ? 'Simpan Rekening' : 'Hubungkan Akun',
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
