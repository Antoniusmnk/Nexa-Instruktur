import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../finance/finance_service.dart';
import '../models/user_account.dart';
import 'api_config.dart';
import 'app_session.dart';

class InstructorApiService {
  InstructorApiService._();

  static Future<void> syncInstructorSession() async {
    if (ApiConfig.token == null || ApiConfig.token!.isEmpty) return;
    try {
      final meRes = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/auth/me'),
              headers: ApiConfig.headers())
          .timeout(const Duration(seconds: 10));
      if (meRes.statusCode == 200) {
        final userMap =
            (jsonDecode(meRes.body) as Map<String, dynamic>)['user']
                as Map<String, dynamic>;
        AppSession.instance.syncFromBackendUser(userMap);
      }

      final coursesRes = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/instructor/courses'),
              headers: ApiConfig.headers())
          .timeout(const Duration(seconds: 10));
      if (coursesRes.statusCode == 200) {
        final rawList =
            ((jsonDecode(coursesRes.body) as Map<String, dynamic>)['courses']
                    as List<dynamic>?) ??
                [];
        final mapped = rawList.map((raw) {
          final c = raw as Map<String, dynamic>;
          return Course(
            id: c['id'].toString(),
            title: (c['title'] as String?) ?? 'Kursus',
            instructor: AppSession.instance.userOrGuest.displayName,
            price: (c['price'] as num?)?.toInt() ?? 0,
            rating: (c['rating_avg'] as num?)?.toDouble() ?? 0,
            students: (c['enrollments_count'] as num?)?.toInt() ?? 0,
            description: c['description'] as String?,
            thumbnail: c['thumbnail_url'] as String?,
            videoPath: c['material_url'] as String?,
          );
        }).toList();
        AppSession.instance.replaceSyncedCourses(mapped);
      }

      final finRes = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/instructor/finance'),
              headers: ApiConfig.headers())
          .timeout(const Duration(seconds: 10));
      if (finRes.statusCode == 200) {
        final body = jsonDecode(finRes.body) as Map<String, dynamic>;
        final balance = (body['balance'] as num?)?.toInt() ?? 0;
        AppSession.instance.setBalance(balance);
        FinanceService.instance.syncFromBackend(
          recentSales: (body['recent_sales'] as List<dynamic>?) ?? [],
          withdrawalsList: (body['withdrawals'] as List<dynamic>?) ?? [],
        );
      }
    } catch (e) {
      debugPrint('syncInstructorSession skipped: $e');
    }
  }

  static Future<void> updateProfile({
    required String name,
    String? phone,
    String? bio,
    String? expertise,
    String? avatarPath,
  }) async {
    if (ApiConfig.token == null) return;
    try {
      if (avatarPath != null && avatarPath.isNotEmpty) {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
        );
        request.headers['Accept'] = 'application/json';
        request.headers['Authorization'] = 'Bearer ${ApiConfig.token}';
        request.fields['name'] = name;
        if (phone != null) request.fields['phone'] = phone;
        if (bio != null) request.fields['bio'] = bio;
        if (expertise != null) request.fields['expertise'] = expertise;
        request.files
            .add(await http.MultipartFile.fromPath('avatar', avatarPath));
        await request.send().timeout(const Duration(seconds: 20));
        return;
      }

      await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
            headers: ApiConfig.headers(),
            body: jsonEncode({
              'name': name,
              'phone': ?phone,
              'bio': ?bio,
              'expertise': ?expertise,
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('updateProfile skipped: $e');
    }
  }

  static Future<int?> createCourse({
    required String title,
    required String description,
    required int price,
    int categoryId = 1,
    String? thumbnailPath,
    String? materialPath,
  }) async {
    if (ApiConfig.token == null) return null;
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/instructor/courses'),
      );
      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer ${ApiConfig.token}';
      request.fields['category_id'] = categoryId.toString();
      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['status'] = 'active';

      if (thumbnailPath != null && thumbnailPath.isNotEmpty) {
        request.files
            .add(await http.MultipartFile.fromPath('thumbnail', thumbnailPath));
      }
      if (materialPath != null && materialPath.isNotEmpty) {
        request.files
            .add(await http.MultipartFile.fromPath('material', materialPath));
      }

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final body = await streamed.stream.bytesToString();
      if (streamed.statusCode == 200 || streamed.statusCode == 201) {
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        return ((decoded['course'] as Map<String, dynamic>)['id'] as num)
            .toInt();
      }
    } catch (e) {
      debugPrint('createCourse upload failed: $e');
    }
    return null;
  }

  static Future<bool> submitWithdrawal({
    required int amount,
    required String method,
    required String accountNumber,
    String? accountName,
  }) async {
    if (ApiConfig.token == null) return false;
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/instructor/withdrawals'),
            headers: ApiConfig.headers(),
            body: jsonEncode({
              'amount': amount,
              'method': method,
              'account_number': accountNumber,
              'account_name': ?accountName,
            }),
          )
          .timeout(const Duration(seconds: 10));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
