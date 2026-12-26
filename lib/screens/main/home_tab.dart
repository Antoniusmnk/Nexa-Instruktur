import 'package:flutter/material.dart';
import '../../finance/finance_service.dart';
import '../../finance/pendapatan_page.dart';
import '../../models/user_account.dart';
import '../../services/app_session.dart';
import '../../services/instructor_api_service.dart';
import '../../utils/format.dart';
import '../../widgets/course_tile.dart';
import '../../widgets/empty_hint.dart';
import '../../widgets/tap_scale.dart';
import '../profile/course_detail_page.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback? onOpenCourses;
  final VoidCallback? onOpenProfile;

  const HomeTab({
    super.key,
    this.onOpenCourses,
    this.onOpenProfile,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const Color _maroon = Color(0xFF800E13);
  static const Color _maroonDark = Color(0xFF5E090D);

  @override
  void initState() {
    super.initState();
    InstructorApiService.syncInstructorSession();
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'NX';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final finance = FinanceService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([AppSession.instance, finance]),
      builder: (context, _) {
        final user = AppSession.instance.userOrGuest;
        final incomes = List<IncomeItem>.from(finance.incomes)
          ..sort((a, b) => b.date.compareTo(a.date));
        final totalIncome =
            incomes.fold<int>(0, (sum, item) => sum + item.amount);
        final displayIncome = totalIncome > 0 ? totalIncome : user.balance;
        final buyerCount =
            incomes.isNotEmpty ? incomes.length : user.totalStudents;

        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          body: RefreshIndicator(
            color: _maroon,
            onRefresh: () => InstructorApiService.syncInstructorSession(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(
                    context: context,
                    user: user,
                    displayIncome: displayIncome,
                    buyerCount: buyerCount,
                  ),
                  const SizedBox(height: 20),
                  _SectionHeader(
                    title: 'Penjualan Terbaru',
                    onSeeAll: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PendapatanPage(showBottomNav: true),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (incomes.isEmpty)
                    const EmptyHint(
                      icon: Icons.receipt_long_outlined,
                      text: 'Belum ada penjualan.\n'
                          'Penjualan kursus Anda akan muncul di sini.',
                    )
                  else
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          for (var i = 0;
                              i < finalItems(incomes).length;
                              i++) ...[
                            _SaleListRow(item: finalItems(incomes)[i]),
                            if (i < finalItems(incomes).length - 1)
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
                  const SizedBox(height: 20),
                  _SectionHeader(
                    title: 'Kursus Terbaru',
                    onSeeAll: widget.onOpenCourses,
                  ),
                  const SizedBox(height: 12),
                  if (user.courses.isEmpty)
                    const EmptyHint(
                      icon: Icons.menu_book_outlined,
                      text: 'Belum ada kursus.\n'
                          'Buat kursus pertama Anda di menu Kursus.',
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TapScale(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CourseDetailPage.forCourse(user.courses.first),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: CourseTile(course: user.courses.first),
                        ),
                      ),
                    ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<IncomeItem> finalItems(List<IncomeItem> incomes) =>
      incomes.take(5).toList();

  Widget _buildHeader({
    required BuildContext context,
    required UserAccount user,
    required int displayIncome,
    required int buyerCount,
  }) {
    final topPad = MediaQuery.of(context).padding.top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 58),
          padding: EdgeInsets.fromLTRB(22, topPad + 16, 22, 74),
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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greetingForNow(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: widget.onOpenProfile,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _initials(user.displayName),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _maroon,
                    ),
                  ),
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
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Pendapatan',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(displayIncome),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _maroon,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${user.totalCourses} Kursus',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      '$buyerCount Pembeli',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: const Text(
                'Lihat semua',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF800E13),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SaleListRow extends StatelessWidget {
  final IncomeItem item;

  const _SaleListRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final initial =
        item.buyer.trim().isNotEmpty ? item.buyer.trim()[0].toUpperCase() : 'P';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFF9EBEB),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF800E13),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.buyer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11.5,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '+${formatRupiah(item.amount)}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2EB85C),
            ),
          ),
        ],
      ),
    );
  }
}
