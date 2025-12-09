import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wisby_2/features/auth/modals/models.dart';


class ApiClient {
  static const String baseUrl = "https://wisby.donext.org";
  String? _idToken;

  void setToken(String token) {
    _idToken = token;
    print('API Client - Token set: ${token.isNotEmpty ? "${token.substring(0, 20)}..." : "empty"}');
  }

  void clearToken() {
    _idToken = null;
    print('API Client - Token cleared');
  }

  Map<String, String> _getHeaders() {
    final headers = {'Content-Type': 'application/json'};
    if (_idToken != null) {
      headers['Authorization'] = 'Bearer $_idToken';
      print('API Client - Adding Authorization header');
    } else {
      print('API Client - WARNING: No token available for Authorization header');
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl$endpoint'), headers: _getHeaders())
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> patch(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    print('API Response - Status: ${response.statusCode}, Body: ${response.body}');
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized - Please login again');
    } else if (response.statusCode == 403) {
      throw Exception('Access denied');
    } else if (response.statusCode == 500) {
      throw Exception('Server error - Please check if you are logged in correctly');
    } else {
      throw Exception('Request failed with status ${response.statusCode}: ${response.body}');
    }
  }
}

class ApiService {
  final ApiClient _client = ApiClient();

  void setToken(String token) {
    _client.setToken(token);
  }

  void clearToken() {
    _client.clearToken();
  }

  // Authentication methods
  Future<Map<String, dynamic>> signIn(String email, String password, bool rememberMe) async {
    final response = await _client.post('/api/auth/sign-in/email', {
      'email': email,
      'password': password,
      'rememberMe': rememberMe,
    });
    return response;
  }

  Future<Map<String, dynamic>> signUp(String name, String email, String password) async {
    final response = await _client.post('/api/auth/sign-up/email', {
      'name': name,
      'email': email,
      'password': password,
      'rememberMe': true,
    });
    return response;
  }

  Future<Map<String, dynamic>> getSession() async {
    final response = await _client.get('/api/auth/get-session');
    return response;
  }

  Future<Map<String, dynamic>> signOut() async {
    final response = await _client.post('/api/auth/sign-out', {});
    clearToken();
    return response;
  }

  // Fetch all grades
  Future<List<Grade>> fetchGrades() async {
    final response = await _client.get('/api/grades?limit=100');
    final List<dynamic> data = response['data'];
    return data.map((json) => Grade.fromJson(json)).toList();
  }

  // Fetch subjects by grade
  Future<List<Subject>> fetchSubjects(String gradeId) async {
    final response = await _client.get('/api/subjects?gradeId=$gradeId&limit=100');
    final List<dynamic> data = response['data'];
    return data.map((json) => Subject.fromJson(json)).toList();
  }

  // Fetch lessons by subject
  Future<List<Lesson>> fetchLessons(String subjectId) async {
    final response = await _client.get('/api/lessons?subjectId=$subjectId&limit=100');
    final List<dynamic> data = response['data'];
    return data.map((json) => Lesson.fromJson(json)).toList();
  }

  // Fetch quizzes (for lessons)
  Future<List<Quiz>> fetchQuizzesByLesson(String lessonId) async {
    final response = await _client.get('/api/quizzes?lessonId=$lessonId&isPublished=true&limit=100');
    final List<dynamic> data = response['data'];
    return data.map((json) => Quiz.fromJson(json)).toList();
  }

  // Fetch past papers (quizzes without lessonId for a subject)
  Future<List<Quiz>> fetchPastPapers(String subjectId) async {
    final response = await _client.get('/api/quizzes/published?subjectId=$subjectId&limit=100');
    final List<dynamic> data = response['data'];
    return data.map((json) => Quiz.fromJson(json)).toList();
  }

  // Fetch quiz details for taking
  Future<Map<String, dynamic>> fetchQuizToTake(String quizId) async {
    final response = await _client.get('/api/quizzes/$quizId/take');
    return response;
  }

  // Start quiz attempt
  Future<Attempt> startQuizAttempt(String quizId) async {
    final response = await _client.post('/api/quizzes/$quizId/attempt', {'quizId': quizId});
    return Attempt.fromJson(response);
  }

  // Submit quiz answers
  Future<Map<String, dynamic>> submitQuizAttempt(
    String quizId,
    String attemptId,
    List<Map<String, String>> answers,
  ) async {
    final response = await _client.post(
      '/api/quizzes/$quizId/attempt/$attemptId/submit',
      {'answers': answers},
    );
    return response;
  }

  // Fetch quiz results
  Future<Map<String, dynamic>> fetchQuizResults(String quizId, String attemptId) async {
    final response = await _client.get('/api/quizzes/$quizId/attempt/$attemptId/results');
    return response;
  }

  // Fetch quiz attempts (history)
  Future<List<Attempt>> fetchQuizAttempts(String quizId) async {
    final response = await _client.get('/api/quizzes/$quizId/attempts?limit=100');
    final List<dynamic> data = response['data'];
    return data.map((json) => Attempt.fromJson(json)).toList();
  }
}