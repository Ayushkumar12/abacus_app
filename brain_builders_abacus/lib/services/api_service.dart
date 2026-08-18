import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/user.dart';
import '../models/course.dart';
import '../models/quiz.dart';
import '../models/question.dart';
import '../models/announcement.dart';
import '../models/gallery_item.dart';
import '../models/student_level.dart';
import '../models/user_model.dart';
import '../providers/realtime_sync_provider.dart';

class ApiService {
  static const String _baseUrl = 'https://back.brainbuilderchess.com/abacus-api';

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  
  ApiService._internal();

  static String formatUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    var url = rawUrl.trim();

    // If it's an external third-party image host (Unsplash, etc.), keep as is
    if (url.startsWith('http://') || url.startsWith('https://')) {
      final uri = Uri.tryParse(url);
      if (uri != null) {
        final host = uri.host.toLowerCase();
        if (!host.contains('localhost') &&
            !host.contains('127.0.0.1') &&
            !host.contains('103.190.93.169') &&
            !host.contains('brainbuilderchess.com')) {
          return url;
        }
      }
    }

    // Replace internal / legacy host patterns with canonical HTTPS domain
    url = url.replaceAll(RegExp(r'https?:\/\/(127\.0\.0\.1|localhost)(:\d+)?', caseSensitive: false), 'https://back.brainbuilderchess.com')
             .replaceAll(RegExp(r'https?:\/\/app2\.brainbuilderchess\.com(:\d+)?', caseSensitive: false), 'https://back.brainbuilderchess.com')
             .replaceAll(RegExp(r'https?:\/\/103\.190\.93\.169(:\d+)?', caseSensitive: false), 'https://back.brainbuilderchess.com');

    // Canonicalize API prefix
    if (url.contains('/api/')) {
      url = url.replaceAll('/abacus-api/', '/api/')
               .replaceFirst('/api/', '/abacus-api/');
    }

    // Canonicalize uploads prefix
    if (url.contains('/uploads/')) {
      url = url.replaceAll('/abacus-uploads/', '/uploads/')
               .replaceFirst('/uploads/', '/abacus-uploads/');
    } else if (url.startsWith('uploads/')) {
      url = 'https://back.brainbuilderchess.com/abacus-uploads/${url.substring(8)}';
    }

    // Ensure absolute HTTPS URL
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      final relative = url.startsWith('/') ? url : '/$url';
      url = 'https://back.brainbuilderchess.com$relative';
    }

    return url;
  }

  static Future<void> downloadAndInstallApkInApp(
    BuildContext context,
    String? rawUrl, {
    String? customFilename,
  }) async {
    final formattedUrl = formatUrl(rawUrl);
    if (formattedUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid download URL')),
      );
      return;
    }

    final syncProvider = Provider.of<RealtimeSyncProvider>(context, listen: false);
    
    try {
      final fileName = customFilename ?? formattedUrl.split('/').last.split('?').first;
      final safeFileName = fileName.isEmpty ? 'app_update.apk' : fileName;

      Directory dir;
      if (Platform.isAndroid) {
        dir = (await getExternalStorageDirectory()) ?? (await getApplicationDocumentsDirectory());
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final savePath = path.join(dir.path, safeFileName);
      final file = File(savePath);

      syncProvider.startDownload('Downloading update file...');
      syncProvider.updateDownloadProgress(0.01);

      final client = http.Client();
      final request = http.Request('GET', Uri.parse(formattedUrl));
      final response = await client.send(request).timeout(const Duration(minutes: 30));

      final totalBytes = response.contentLength ?? 0;
      int downloadedBytes = 0;
      final sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        downloadedBytes += chunk.length;
        if (totalBytes > 0) {
          final progress = downloadedBytes / totalBytes;
          final downloadedMb = (downloadedBytes / (1024 * 1024)).toStringAsFixed(1);
          final totalMb = (totalBytes / (1024 * 1024)).toStringAsFixed(1);
          syncProvider.startDownload('Downloading update: $downloadedMb MB / $totalMb MB');
          syncProvider.updateDownloadProgress(progress);
        } else {
          final downloadedMb = (downloadedBytes / (1024 * 1024)).toStringAsFixed(1);
          syncProvider.startDownload('Downloading update: $downloadedMb MB');
        }
      }

      await sink.flush();
      await sink.close();
      client.close();

      syncProvider.endDownload();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download complete! Opening $safeFileName...'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }

      try {
        await launchUrl(Uri.file(savePath), mode: LaunchMode.externalApplication);
      } catch (_) {
        try {
          await launchUrl(Uri.parse('file://$savePath'));
        } catch (_) {}
      }
    } catch (e) {
      syncProvider.endDownload();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  static Future<void> launchDownloadUrl(BuildContext context, String? rawUrl) async {
    final formattedUrl = formatUrl(rawUrl);
    if (formattedUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid download URL')),
      );
      return;
    }

    try {
      final uri = Uri.parse(formattedUrl);
      bool launched = false;

      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}

      if (!launched) {
        try {
          launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
        } catch (_) {}
      }

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open download link: $formattedUrl')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching URL: $e')),
        );
      }
    }
  }

  String get baseUrl => _baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- Auth API ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': 'Connection failed: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phone,
    required String level,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'level': level,
          'password': password,
          'role': 'student',
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': 'Registration failed: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    String? profileImage,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/auth/profile'),
        headers: headers,
        body: jsonEncode({
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'profile_image': profileImage,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': 'Profile update failed: ${e.toString()}'};
    }
  }

  // --- Courses API ---
  Future<List<CourseModel>> getCourses() async {
    final response = await http.get(Uri.parse('$baseUrl/courses'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => CourseModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load courses');
  }

  // --- Announcements API ---
  Future<List<AnnouncementModel>> getAnnouncements() async {
    final response = await http.get(Uri.parse('$baseUrl/announcements'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) {
        if (e['apk_url'] != null && e['apk_url'].toString().startsWith('/uploads/')) {
          final baseHost = baseUrl.endsWith('/api')
              ? baseUrl.substring(0, baseUrl.length - 4)
              : baseUrl;
          e['apk_url'] = '$baseHost${e['apk_url']}';
        }
        return AnnouncementModel.fromJson(e);
      }).toList();
    }
    throw Exception('Failed to load announcements');
  }

  // --- Quizzes API ---
  Future<List<QuizModel>> getQuizzes({int? courseId, String? type, String? targetLevel}) async {
    final headers = await _getHeaders();
    final params = <String>[];
    if (courseId != null) params.add('course_id=$courseId');
    if (type != null && type.isNotEmpty) params.add('type=$type');
    if (targetLevel != null && targetLevel.isNotEmpty) params.add('target_level=${Uri.encodeComponent(targetLevel)}');

    String url = '$baseUrl/quizzes';
    if (params.isNotEmpty) {
      url += '?${params.join('&')}';
    }
    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => QuizModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load quizzes');
  }

  Future<List<QuestionModel>> getQuizQuestions(int quizId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/quizzes/$quizId/questions'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => QuestionModel.fromJson(e)).toList();
    }
    if (response.statusCode == 403 || response.statusCode == 400 || response.statusCode == 404) {
      try {
        final errJson = jsonDecode(response.body);
        if (errJson['error'] != null) {
          throw Exception(errJson['error']);
        }
      } catch (e) {
        if (e is Exception) rethrow;
      }
    }
    throw Exception('Failed to load quiz questions (Status: ${response.statusCode})');
  }

  // --- Gallery API ---
  Future<List<GalleryItemModel>> getGallery() async {
    final response = await http.get(Uri.parse('$baseUrl/gallery'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) {
        if (e['image_url'] != null) {
          String url = e['image_url'].toString();
          if (url.contains('/api/gallery/image/')) {
            final index = url.indexOf('/api/gallery/image/');
            final route = url.substring(index);
            final baseHost = baseUrl.endsWith('/api')
                ? baseUrl.substring(0, baseUrl.length - 4)
                : baseUrl;
            e['image_url'] = '$baseHost$route';
          }
        }
        return GalleryItemModel.fromJson(e);
      }).toList();
    }
    throw Exception('Failed to load gallery');
  }

  // --- Leaderboard API ---
  Future<List<dynamic>> getLeaderboard(String timeframe) async {
    final response = await http.get(Uri.parse('$baseUrl/leaderboard?timeframe=$timeframe'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to load leaderboard');
  }

  // --- Quiz Attempts API ---
  Future<bool> submitQuizAttempt(int quizId, int score, int totalQuestions) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/quiz-attempts'),
      headers: headers,
      body: jsonEncode({
        'quiz_id': quizId,
        'score': score,
        'total_questions': totalQuestions,
      }),
    );
    return response.statusCode == 201;
  }

  Future<List<dynamic>> getUserAttempts(int userId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/quiz-attempts/user/$userId'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load user attempts');
  }

  /// Returns quizzes the user has NOT yet completed.
  Future<List<QuizModel>> getIncompleteQuizzes(int userId, {String? type, String? targetLevel}) async {
    final headers = await _getHeaders();
    final params = <String>[];
    if (type != null && type.isNotEmpty) params.add('type=$type');
    if (targetLevel != null && targetLevel.isNotEmpty) params.add('target_level=${Uri.encodeComponent(targetLevel)}');

    String url = '$baseUrl/quizzes/incomplete/$userId';
    if (params.isNotEmpty) {
      url += '?${params.join('&')}';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => QuizModel.fromJson(e)).toList();
    }
    return []; // Return empty on failure instead of throwing
  }

  /// Returns per-quiz stats (best score, attempts) for a user.
  Future<List<dynamic>> getQuizStats(int userId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/quizzes/stats/$userId'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }


  // --- Admin Course CRUD ---
  Future<bool> createCourse(String name, String description, String iconName, {String? iconUrl, String? iconData}) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/courses'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'description': description,
        'icon_name': iconName,
        'icon_url': iconUrl,
        'icon_data': iconData,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateCourse(int id, String name, String description, String iconName, {String? iconUrl, String? iconData}) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/courses/$id'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'description': description,
        'icon_name': iconName,
        'icon_url': iconUrl,
        'icon_data': iconData,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteCourse(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/courses/$id'),
      headers: headers,
    );
    return response.statusCode == 200;
  }

  // --- Admin Announcement & APK Update CRUD ---
  Future<String?> uploadApkFile(
    Uint8List bytes,
    String filename, {
    void Function(double progress)? onProgress,
  }) async {
    final headers = await _getHeaders();

    try {
      if (onProgress != null) onProgress(0.2);
      final base64Str = base64Encode(bytes);
      if (onProgress != null) onProgress(0.5);

      final response = await http.post(
        Uri.parse('$baseUrl/upload-apk'),
        headers: headers,
        body: jsonEncode({
          'filename': filename,
          'base64_data': base64Str,
        }),
      ).timeout(const Duration(minutes: 30));

      if (onProgress != null) onProgress(1.0);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String url = data['apk_url'] ?? '';
        if (url.startsWith('/uploads/')) {
          final baseHost = baseUrl.endsWith('/api')
              ? baseUrl.substring(0, baseUrl.length - 4)
              : baseUrl;
          url = '$baseHost$url';
        }
        return url;
      }
    } catch (e) {
      // Ignore or log upload exception
    }
    return null;
  }

  Future<bool> createAnnouncement(
    String title,
    String content,
    String dateStr, {
    String? apkUrl,
    String? versionName,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/announcements'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'content': content,
        'date_str': dateStr,
        'apk_url': apkUrl,
        'version_name': versionName,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateAnnouncement(
    int id,
    String title,
    String content,
    String dateStr, {
    String? apkUrl,
    String? versionName,
  }) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/announcements/$id'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'content': content,
        'date_str': dateStr,
        'apk_url': apkUrl,
        'version_name': versionName,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteAnnouncement(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/announcements/$id'),
      headers: headers,
    );
    return response.statusCode == 200;
  }

  // --- Admin Quiz CRUD ---
  Future<bool> createQuiz({
    required int courseId,
    required String title,
    required String description,
    required int timeLimit,
    String type = 'practice',
    String targetLevel = 'All Levels',
    bool isActive = true,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/quizzes'),
      headers: headers,
      body: jsonEncode({
        'course_id': courseId,
        'title': title,
        'description': description,
        'time_limit': timeLimit,
        'type': type,
        'target_level': targetLevel,
        'is_active': isActive,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateQuiz({
    required int id,
    required int courseId,
    required String title,
    required String description,
    required int timeLimit,
    String type = 'practice',
    String targetLevel = 'All Levels',
    bool isActive = true,
  }) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/quizzes/$id'),
      headers: headers,
      body: jsonEncode({
        'course_id': courseId,
        'title': title,
        'description': description,
        'time_limit': timeLimit,
        'type': type,
        'target_level': targetLevel,
        'is_active': isActive,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteQuiz(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/quizzes/$id'),
      headers: headers,
    );
    return response.statusCode == 200;
  }

  Future<bool> togglePublishExamResults(int quizId, bool publish) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/admin/quizzes/$quizId/publish-results'),
      headers: headers,
      body: jsonEncode({'is_results_published': publish ? 1 : 0}),
    );
    return response.statusCode == 200;
  }

  // --- Admin Question CRUD ---
  Future<bool> addQuestion({
    required int quizId,
    required String questionText,
    required String optionA,
    required String optionB,
    required String optionC,
    required String optionD,
    required String correctOption,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/quizzes/$quizId/questions'),
      headers: headers,
      body: jsonEncode({
        'question_text': questionText,
        'option_a': optionA,
        'option_b': optionB,
        'option_c': optionC,
        'option_d': optionD,
        'correct_option': correctOption,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateQuestion({
    required int id,
    required String questionText,
    required String optionA,
    required String optionB,
    required String optionC,
    required String optionD,
    required String correctOption,
  }) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/questions/$id'),
      headers: headers,
      body: jsonEncode({
        'question_text': questionText,
        'option_a': optionA,
        'option_b': optionB,
        'option_c': optionC,
        'option_d': optionD,
        'correct_option': correctOption,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteQuestion(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/questions/$id'),
      headers: headers,
    );
    return response.statusCode == 200;
  }

  // --- Admin Gallery CRUD ---
  Future<bool> createGalleryItem(
    String imageUrl, 
    String caption, {
    String? imageBase64, 
    String? mimeType,
    void Function(double progress)? onProgress,
  }) async {
    final headers = await _getHeaders();
    final url = Uri.parse('$baseUrl/gallery');
    
    // If not uploading local image bytes, make a standard request
    if (imageBase64 == null) {
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode({
          if (imageUrl.isNotEmpty) 'image_url': imageUrl,
          'caption': caption,
        }),
      );
      return response.statusCode == 201;
    }

    final body = {
      'caption': caption,
      'image_base64': imageBase64,
      'mime_type': mimeType,
    };
    
    final bodyBytes = utf8.encode(jsonEncode(body));
    final totalBytes = bodyBytes.length;
    
    final request = http.StreamedRequest('POST', url);
    request.headers.addAll(headers);
    request.contentLength = totalBytes;
    
    // Write body in chunks of 16KB
    const chunkSize = 16 * 1024;
    int bytesSent = 0;
    
    Future.microtask(() async {
      try {
        for (int i = 0; i < totalBytes; i += chunkSize) {
          final end = (i + chunkSize < totalBytes) ? i + chunkSize : totalBytes;
          final chunk = bodyBytes.sublist(i, end);
          request.sink.add(chunk);
          bytesSent += chunk.length;
          if (onProgress != null) {
            onProgress(bytesSent / totalBytes);
          }
          await Future.delayed(const Duration(milliseconds: 10));
        }
      } catch (e) {
        request.sink.addError(e);
      } finally {
        request.sink.close();
      }
    });
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return response.statusCode == 201;
  }

  Future<bool> deleteGalleryItem(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/gallery/$id'),
      headers: headers,
    );
    return response.statusCode == 200;
  }

  // --- Admin Stats and Students ---
  Future<Map<String, dynamic>> getAdminStats() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/admin/stats'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load admin stats');
  }

  Future<List<UserModel>> getStudents() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/admin/students'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => UserModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load students list');
  }

  Future<bool> deleteUser(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/users/$id'),
      headers: headers,
    );
    return response.statusCode == 200;
  }

  // --- Student Levels API ---
  Future<List<StudentLevelModel>> getStudentLevels() async {
    final response = await http.get(Uri.parse('$baseUrl/levels'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => StudentLevelModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> createStudentLevel(String name, String description) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/admin/levels'),
      headers: headers,
      body: jsonEncode({'name': name, 'description': description}),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateStudentLevel(int id, String name, String description) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/admin/levels/$id'),
      headers: headers,
      body: jsonEncode({'name': name, 'description': description}),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteStudentLevel(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/levels/$id'),
      headers: headers,
    );
    return response.statusCode == 200;
  }

  // --- Admin User Management CRUD ---
  Future<List<UserAdminModel>> getAdminUsers() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/admin/users'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => UserAdminModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> createAdminUser({
    required String fullName,
    required String email,
    required String phone,
    required String level,
    required String password,
    required String role,
    String status = 'approved',
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/admin/users'),
      headers: headers,
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'level': level,
        'password': password,
        'role': role,
        'status': status,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateAdminUser({
    required int id,
    required String fullName,
    required String email,
    required String phone,
    required String level,
    required String role,
    String status = 'approved',
    String? password,
  }) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/admin/users/$id'),
      headers: headers,
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'level': level,
        'role': role,
        'status': status,
        if (password != null && password.trim().isNotEmpty) 'password': password.trim(),
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> updateUserStatus(int id, String status) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/admin/users/$id/status'),
      headers: headers,
      body: jsonEncode({'status': status}),
    );
    return response.statusCode == 200;
  }

  // --- Admin Assessment Results ---
  Future<List<Map<String, dynamic>>> getAdminQuizResults() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/admin/quiz-results'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data);
    }
    return [];
  }
}
