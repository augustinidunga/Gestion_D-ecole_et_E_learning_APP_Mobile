import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'models.dart';

class ApiService {
  final String baseUrl = kDebugMode 
      ? 'http://10.0.2.2:8000/api/v1' 
      : 'http://127.0.0.1:8000/api/v1'; 
  
  final String token;

  ApiService({required this.token});

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  dynamic _parseResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      final dynamic data = jsonDecode(utf8.decode(response.bodyBytes));
      
      if (data is Map<String, dynamic> && data.containsKey('results')) {
        return data['results'];
      }
      return data;
    } else if (response.statusCode == 401) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    } else {
      throw Exception('Erreur serveur (${response.statusCode})');
    }
  }

  Future<List<AppUser>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/'),
        headers: _headers,
      );

      final data = _parseResponse(response);
      if (data is List) {
        return data.map((json) {
          Role parseRole(String? roleStr) {
            switch (roleStr?.toLowerCase()) {
              case 'teacher':
                return Role.teacher;
              case 'admin':
                return Role.admin;
              default:
                return Role.student;
            }
          }

          return AppUser(
            id: json['id'].toString(),
            name: json['full_name'] ?? json['username'] ?? 'Sans nom',
            email: json['email'] ?? '',
            password: '',
            role: parseRole(json['role']),
            title: json['title'],
            active: json['is_active'] ?? true,
          );
        }).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Erreur de connexion au serveur : $e');
    }
  }

  Future<List<Quiz>> getQuizzes() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/quizzes/'),
        headers: _headers,
      );

      final data = _parseResponse(response);
      if (data is List) {
        return data.map((json) => Quiz.fromApiJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Erreur de connexion au serveur : $e');
    }
  }

  Future<Quiz> createQuiz({
    required String courseId,
    required String title,
    String description = '',
    bool isPublished = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/quizzes/'),
        headers: _headers,
        body: jsonEncode({
          'course': int.parse(courseId),
          'title': title,
          'description': description,
          'kind': 'quiz',
          'is_published': isPublished,
        }),
      );

      final data = _parseResponse(response);
      return Quiz.fromApiJson(data as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Erreur lors de la création du quiz : $e');
    }
  }
}