import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/course.dart';
import '../models/quiz.dart';
import '../models/question.dart';
import '../models/announcement.dart';
import '../models/gallery_item.dart';

class ApiService {
  String _baseUrl = 'https://app2.brainbuilderchess.com/api';
  bool _hasChecked = false;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  
  ApiService._internal();

  void _checkBackendUrl() async {
    try {
      // Ping the dev tunnel to check if it is active
      final response = await http.get(Uri.parse('https://app2.brainbuilderchess.com/api/courses')).timeout(const Duration(seconds: 2));
      if (response.statusCode != 200) {
        _useFallback();
      }
    } catch (_) {
      _useFallback();
    }
  }

  void _useFallback() {
    try {
      if (Platform.isAndroid) {
        _baseUrl = 'https://app2.brainbuilderchess.com/api';
        return;
      }
    } catch (_) {
      // In web Platform.isAndroid throws, fall back to localhost
    }
    _baseUrl = 'https://app2.brainbuilderchess.com/api';
  }

  String get baseUrl {
    if (!_hasChecked) {
      _hasChecked = true;
      Future.delayed(const Duration(milliseconds: 500), () {
        _checkBackendUrl();
      });
    }
    return _baseUrl;
  }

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
      return data.map((e) => AnnouncementModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load announcements');
  }

  // --- Quizzes API ---
  Future<List<QuizModel>> getQuizzes({int? courseId}) async {
    String url = '$baseUrl/quizzes';
    if (courseId != null) {
      url += '?course_id=$courseId';
    }
    final response = await http.get(Uri.parse(url));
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
    throw Exception('Failed to load quiz questions');
  }

  // --- Gallery API ---
  Future<List<GalleryItemModel>> getGallery() async {
    final response = await http.get(Uri.parse('$baseUrl/gallery'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => GalleryItemModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load gallery');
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

  // --- Admin Course CRUD ---
  Future<bool> createCourse(String name, String description, String iconName) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/courses'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'description': description,
        'icon_name': iconName,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateCourse(int id, String name, String description, String iconName) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/courses/$id'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'description': description,
        'icon_name': iconName,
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

  // --- Admin Announcement CRUD ---
  Future<bool> createAnnouncement(String title, String content, String dateStr) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/announcements'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'content': content,
        'date_str': dateStr,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateAnnouncement(int id, String title, String content, String dateStr) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/announcements/$id'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'content': content,
        'date_str': dateStr,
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
  Future<bool> createQuiz(int courseId, String title, String description) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/quizzes'),
      headers: headers,
      body: jsonEncode({
        'course_id': courseId,
        'title': title,
        'description': description,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateQuiz(int id, int courseId, String title, String description) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/quizzes/$id'),
      headers: headers,
      body: jsonEncode({
        'course_id': courseId,
        'title': title,
        'description': description,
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
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/gallery'),
      headers: headers,
      body: jsonEncode({
        if (imageUrl.isNotEmpty) 'image_url': imageUrl,
        'caption': caption,
        'image_base64': ?imageBase64,
        'mime_type': ?mimeType,
      }),
    );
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
}
