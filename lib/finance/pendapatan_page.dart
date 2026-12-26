import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/instructor_api_service.dart';
import 'finance_service.dart';
import 'finance_widgets.dart';

class PendapatanPage extends StatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onNavTap;

  const PendapatanPage({
    super.key,
    this.showBottomNav = true,
    this.onNavTap,
  });

  @override
  State<PendapatanPage> createState() => _PendapatanPageState();
}

class _PendapatanPageState extends State<PendapatanPage> {
  static const Color _maroon = Color(0xFF800E13);
  static const Color _maroonDark = Color(0xFF5E090D);
  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String _selectedMonthKey = 'all';

  @override
  void initState() {
    super.initState();
    InstructorApiService.syncInstructorSession();
  }

  String _monthKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  String _monthLabelFromKey(String key) {
    final parts = key.split('-');
    if (parts.length != 2) return key;
    final y = int.tryParse(parts[0]) ?? 2026;
    final m = int.tryParse(parts[1]) ?? 1;
    return '${_monthNames[(m - 1).clamp(0, 11)]} $y';
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    final service = FinanceService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      bottomNavigationBar: widget.showBottomNav
          ? NexaBottomNav(currentIndex: 2, onTap: widget.onNavTap)
          : null,
      body: AnimatedBuilder(
        animation: service,
        builder: (context, _) {
          final allItems = List<IncomeItem>.from(service.incomes)
            ..sort((a, b) => b.date.compareTo(a.date));

          final monthKeys = <String>[];
          for (final item in allItems) {
            final k = _monthKey(item.date);
            if (!monthKeys.contains(k)) monthKeys.add(k);
          }

          final activeKey =
              (_selectedMonthKey == 'all' || monthKeys.contains(_selectedMonthKey))
                  ? _selectedMonthKey
                  : 'all';

          final filtered = activeKey == 'all'
              ? allItems
              : allItems.where((e) => _monthKey(e.date) == activeKey).toList();

          final totalAmount =
              filtered.fold<int>(0, (sum, item) => sum + item.amount);

          // Kelompokkan item per bulan untuk tampilan mutasi rapi
          final grouped = <String, List<IncomeItem>>{};
          for (final item in filtered) {
            final k = _monthKey(item.date);
            grouped.putIfAbsent(k, () => []).add(item);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderWithSummary(
                totalAmount: totalAmount,
                txCount: filtered.length,
              ),
              const SizedBox(height: 16),
              _buildMonthFilterChips(monthKeys, activeKey),
              const SizedBox(height: 14),
              Expanded(
                child: RefreshIndicator(
                  color: _maroon,
                  onRefresh: () => InstructorApiService.syncInstructorSession(),
                  child: filtered.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 60),
                            Center(
                              child: Text(
                                'Belum ada pendapatan masuk.\nMutasi transaksi dari pembelian kelas akan tampil di sini.',
                                textAlign: TextAlign.center,
                                style: nexaText(13, color: Colors.black54),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          itemCount: grouped.length,
                          itemBuilder: (context, groupIdx) {
                            final key = grouped.keys.elementAt(groupIdx);
                            final groupItems = grouped[key]!;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _monthLabelFromKey(key),
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1F2937),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.04),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        for (var i = 0;
                                            i < groupItems.length;
                                            i++) ...[
                                          _IncomeRow(item: groupItems[i]),
                                          if (i < groupItems.length - 1)
                                            const Divider(
                                              height: 1,
                                              indent: 16,
                                              endIndent: 16,
                                              color: Color(0xFFF1F5F9),
                                            ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderWithSummary({
    required int totalAmount,
    required int txCount,
  }) {
    final topPad = MediaQuery.of(context).padding.top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 46),
          padding: EdgeInsets.fromLTRB(16, topPad + 12, 20, 62),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_maroon, _maroonDark],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rincian Pendapatan',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Mutasi dana masuk dari pembelian kelas',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Pendapatan',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rp(totalAmount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _maroon,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 42, color: const Color(0xFFE5E7EB)),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Transaksi Masuk',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$txCount',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthFilterChips(List<String> monthKeys, String activeKey) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _monthPill('Semua', 'all', activeKey == 'all'),
          for (final key in monthKeys) ...[
            const SizedBox(width: 10),
            _monthPill(
              _monthLabelFromKey(key),
              key,
              activeKey == key,
            ),
          ],
        ],
      ),
    );
  }

  Widget _monthPill(String label, String key, bool active) {
    return GestureDetector(
      onTap: () => setState(() => _selectedMonthKey = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: active ? _maroon : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: active ? _maroon : const Color(0xFFE5E7EB),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : const Color(0xFF374151),
          ),
        ),
      ),
    );
  }
}

class _IncomeRow extends StatelessWidget {
  final IncomeItem item;

  const _IncomeRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: NexaColors.greenSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_upward_rounded,
              color: NexaColors.green,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${fmtDateShort(item.date)} • ${item.buyer}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '+${rp(item.amount)}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: NexaColors.green,
            ),
          ),
        ],
      ),
    );
  }
}
