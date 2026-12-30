import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/colors.dart';
import '../models/user_account.dart';
import '../services/app_session.dart';
import '../services/instructor_api_service.dart';
import '../utils/format.dart';
import '../widgets/empty_hint.dart';
import '../widgets/nexa_bottom_nav.dart';
import 'main/main_shell.dart';
import 'profile/course_detail_page.dart';

enum _SalesFilter { semua, terlaris, belumTerjual }

class TombolHistory extends StatelessWidget {
  const TombolHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HistoryKursusPage()),
      ),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.history, color: Colors.white, size: 24),
      ),
    );
  }
}

class HistoryKursusPage extends StatefulWidget {
  const HistoryKursusPage({super.key});

  @override
  State<HistoryKursusPage> createState() => _HistoryKursusPageState();
}

class _HistoryKursusPageState extends State<HistoryKursusPage> {
  _SalesFilter _filter = _SalesFilter.semua;

  @override
  void initState() {
    super.initState();
    InstructorApiService.syncInstructorSession();
  }

  List<Course> _filteredCourses(List<Course> all) {
    switch (_filter) {
      case _SalesFilter.semua:
        final copy = List<Course>.from(all);
        copy.sort((a, b) => b.students.compareTo(a.students));
        return copy;
      case _SalesFilter.terlaris:
        final sold = all.where((c) => c.students > 0).toList();
        sold.sort((a, b) => b.students.compareTo(a.students));
        return sold;
      case _SalesFilter.belumTerjual:
        return all.where((c) => c.students == 0).toList();
    }
  }

  String get _sectionTitle {
    switch (_filter) {
      case _SalesFilter.semua:
        return 'Daftar Semua Kursus';
      case _SalesFilter.terlaris:
        return 'Daftar Kursus Terlaris';
      case _SalesFilter.belumTerjual:
        return 'Daftar Kursus Belum Terjual';
    }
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

    return ListenableBuilder(
      listenable: AppSession.instance,
      builder: (context, _) {
        final courses = AppSession.instance.userOrGuest.courses;
        final totalCourses = courses.length;
        final totalPurchased =
            courses.fold<int>(0, (sum, c) => sum + c.students);
        final totalRevenue = courses.fold<int>(
          0,
          (sum, c) => sum + (c.price * c.students),
        );
        final displayed = _filteredCourses(courses);

        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderWithSummary(
                totalCourses: totalCourses,
                totalPurchased: totalPurchased,
                totalRevenue: totalRevenue,
              ),
              const SizedBox(height: 16),
              _buildFilterChips(),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _sectionTitle,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primaryMaroon,
                  onRefresh: () => InstructorApiService.syncInstructorSession(),
                  child: displayed.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 36),
                            EmptyHint(
                              icon: Icons.shopping_bag_outlined,
                              text: _filter == _SalesFilter.terlaris
                                  ? 'Belum ada kursus yang terjual.\nPenjualan dari pelajar akan muncul di sini.'
                                  : _filter == _SalesFilter.belumTerjual
                                      ? 'Tidak ada kursus yang belum terjual.'
                                      : 'Belum ada kursus.\nBuat kursus terlebih dahulu untuk melihat riwayat penjualan.',
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: displayed.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (_, i) =>
                              _GroupedCourseSalesCard(course: displayed[i]),
                        ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: NexaBottomNav(
            currentIndex: 1,
            onTap: (i) => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => MainShell(initialIndex: i)),
              (route) => false,
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderWithSummary({
    required int totalCourses,
    required int totalPurchased,
    required int totalRevenue,
  }) {
    final topPad = MediaQuery.of(context).padding.top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 52),
          padding: EdgeInsets.fromLTRB(16, topPad + 12, 20, 68),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF800E13), Color(0xFF5E090D)],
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
                onTap: () => Navigator.of(context).maybePop(),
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
                      'Riwayat Penjualan',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Ringkasan performa kelas Anda',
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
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
                  child: _SummaryMetric(
                    icon: Icons.smart_display_outlined,
                    value: '$totalCourses',
                    label: 'Kursus',
                  ),
                ),
                Container(width: 1, height: 42, color: const Color(0xFFE5E7EB)),
                Expanded(
                  child: _SummaryMetric(
                    icon: Icons.shopping_bag_outlined,
                    value: '$totalPurchased',
                    label: 'Total Dibeli',
                  ),
                ),
                Container(width: 1, height: 42, color: const Color(0xFFE5E7EB)),
                Expanded(
                  child: _SummaryMetric(
                    icon: Icons.account_balance_wallet_outlined,
                    value: formatRupiah(totalRevenue),
                    label: 'Pendapatan',
                    highlightValue: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _filterPill('Semua', _SalesFilter.semua),
          const SizedBox(width: 10),
          _filterPill('Terlaris', _SalesFilter.terlaris),
          const SizedBox(width: 10),
          _filterPill('Belum Terjual', _SalesFilter.belumTerjual),
        ],
      ),
    );
  }

  Widget _filterPill(String label, _SalesFilter value) {
    final active = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF800E13) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: active ? const Color(0xFF800E13) : const Color(0xFFE5E7EB),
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

class _SummaryMetric extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool highlightValue;

  const _SummaryMetric({
    required this.icon,
    required this.value,
    required this.label,
    this.highlightValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFFF9EBEB),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF800E13), size: 17),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: highlightValue ? 13 : 16,
            fontWeight: FontWeight.w700,
            color: highlightValue
                ? const Color(0xFF800E13)
                : const Color(0xFF111827),
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}

class _GroupedCourseSalesCard extends StatelessWidget {
  final Course course;

  const _GroupedCourseSalesCard({required this.course});

  @override
  Widget build(BuildContext context) {
    final unitPrice =
        course.price == 0 ? 'Gratis' : formatRupiah(course.price);
    final totalEarned = formatRupiah(course.price * course.students);

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CourseDetailPage.forCourse(course),
        ),
      ),
      borderRadius: BorderRadius.circular(16),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CourseThumb(course: course),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Harga satuan: $unitPrice',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9EBEB),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.shopping_bag_rounded,
                              size: 13,
                              color: Color(0xFF800E13),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${course.students} Terjual',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF800E13),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        totalEarned,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF800E13),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: Color(0xFF9CA3AF),
                      ),
                    ],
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

class _CourseThumb extends StatelessWidget {
  final Course course;

  const _CourseThumb({required this.course});

  Widget _fallback() => Container(
        width: 72,
        height: 72,
        padding: const EdgeInsets.all(6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF800E13),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          course.title.toUpperCase(),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 9,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final path = course.thumbnail;
    if (path == null || path.isEmpty) return _fallback();

    final isAsset = path.startsWith('assets/');
    final isNetwork = path.startsWith('http://') || path.startsWith('https://');
    if (!isAsset && !isNetwork && kIsWeb) return _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: isAsset
          ? Image.asset(
              path,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(),
            )
          : isNetwork
              ? Image.network(
                  path,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _fallback(),
                )
              : Image.file(
                  File(path),
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _fallback(),
                ),
    );
  }
}
