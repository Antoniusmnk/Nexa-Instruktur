import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/colors.dart';
import 'finance_widgets.dart' show nexaText;
import 'hubungkan_sheet.dart';
import 'transfer_methods.dart';
import 'transfer_widgets.dart';

/// Halaman "Metode Transfer" dengan 3 tab: Semua, E-Wallet, Bank.
/// Dibuka dari teks "Lihat Semua" di halaman Tarik Dana.
class MetodeTransferPage extends StatefulWidget {
  static const String routeName = '/metode-transfer';

  /// 0 = Semua, 1 = E-Wallet, 2 = Bank
  final int initialTab;
  const MetodeTransferPage({super.key, this.initialTab = 0});

  @override
  State<MetodeTransferPage> createState() => _MetodeTransferPageState();
}

class _MetodeTransferPageState extends State<MetodeTransferPage> {
  late int _tab = widget.initialTab;
  final _store = TransferMethodStore.instance;

  static const _tabs = ['Semua', 'E-Wallet', 'Bank'];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            return Column(
              children: [
                _header(context),
                const SizedBox(height: 16),
                _tabRow(),
                const SizedBox(height: 12),
                Expanded(child: _list()),
                _bottomBar(context),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 56),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Text('Metode Transfer',
              style: nexaText(18, weight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _tabRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(_tabs.length, (i) {
          final active = i == _tab;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() => _tab = i),
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : const Color(0xFFEFEFEF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _tabs[i],
                  style: nexaText(12,
                      weight: FontWeight.w700,
                      color: active ? Colors.white : const Color(0xFF7A7A7A)),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _list() {
    final children = <Widget>[];

    void section(String title, List<TransferMethod> items, {bool header = false}) {
      if (header) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(title, style: nexaText(13, weight: FontWeight.w700)),
        ));
      }
      for (final m in items) {
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _MethodTile(method: m, store: _store),
        ));
      }
    }

    if (_tab == 0) {
      section('E-Wallet', TransferMethodStore.ewallets, header: true);
      children.add(const SizedBox(height: 4));
      section('Bank', TransferMethodStore.banks, header: true);
    } else if (_tab == 1) {
      section('E-Wallet', TransferMethodStore.ewallets);
    } else {
      section('Bank', TransferMethodStore.banks);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      children: children,
    );
  }

  Widget _bottomBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE6E6E6))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: MaroonButton(
            label: 'Gunakan ${_store.selected.name}',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final TransferMethod method;
  final TransferMethodStore store;
  const _MethodTile({required this.method, required this.store});

  @override
  Widget build(BuildContext context) {
    final account = store.accountOf(method.id);
    final connected = account != null;
    final selected = store.selected.id == method.id;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: connected
          ? () => store.select(method.id)
          : () => hubungkanMetode(context, method),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE6E1E1)),
        ),
        child: Row(
          children: [
            MethodLogo(method: method, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method.name,
                      style: nexaText(14, weight: FontWeight.w700, height: 1.2)),
                  Text(
                    account != null ? account.masked(method) : 'Belum terhubung',
                    style: nexaText(12,
                        color: const Color(0xFF7A7A7A), height: 1.2),
                  ),
                ],
              ),
            ),
            if (account != null)
              _RadioDot(selected: selected)
            else
              _ConnectPill(onTap: () => hubungkanMetode(context, method)),
          ],
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  final bool selected;
  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? const Color(0xFFBDBDBD) : Colors.white,
        border: Border.all(color: const Color(0xFF8A8A8A), width: 1.2),
      ),
    );
  }
}

class _ConnectPill extends StatelessWidget {
  final VoidCallback onTap;
  const _ConnectPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary),
        ),
        child: Text('Hubungkan',
            style: nexaText(11, weight: FontWeight.w700, color: AppColors.primary)),
      ),
    );
  }
}
