import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/post.dart';

/// Lỗi trả về từ API (kèm mã HTTP để màn hình xử lý, ví dụ 401 -> đăng nhập lại).
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Kết quả đăng nhập / kích hoạt tài khoản.
class AuthResult {
  final String token;
  final Student? student;

  AuthResult(this.token, this.student);
}

/// Lớp gọi REST API: https://buiphukhuyen.io.vn/api
///
/// - Xác thực: POST /auth/login, POST /auth/register -> nhận Bearer Token
/// - CRUD bài viết: GET/POST /post, GET/PUT/DELETE /post/{id}
///   (Header: `Authorization: Bearer <token>`)
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const String baseUrl = 'https://buiphukhuyen.io.vn/api';
  static const Duration _timeout = Duration(seconds: 15);
  static const String _tokenKey = 'auth_token';

  final http.Client _client = http.Client();
  String? _token;

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  // ------------------------------------------------------------------
  // Quản lý token (lưu vào SharedPreferences để mở lại app không phải đăng nhập)
  // ------------------------------------------------------------------

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Map<String, String> _headers({bool auth = true}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (auth && _token != null) 'Authorization': 'Bearer $_token',
    };
  }

  // ------------------------------------------------------------------
  // Xác thực
  // ------------------------------------------------------------------

  /// POST /api/auth/login  Body: { mssv, password }
  Future<AuthResult> login(String mssv, String password) async {
    final data = await _send(
      () => _client.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers(auth: false),
        body: jsonEncode({'mssv': mssv, 'password': password}),
      ),
    );
    return _handleAuthResponse(data);
  }

  /// POST /api/auth/register  Body: { mssv, full_name, class_name, password }
  /// (Kích hoạt tài khoản lần đầu — MSSV phải có trong danh sách lớp.)
  Future<AuthResult> register({
    required String mssv,
    required String fullName,
    required String className,
    required String password,
  }) async {
    final data = await _send(
      () => _client.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _headers(auth: false),
        body: jsonEncode({
          'mssv': mssv,
          'full_name': fullName,
          'class_name': className,
          'password': password,
        }),
      ),
    );
    return _handleAuthResponse(data);
  }

  Future<AuthResult> _handleAuthResponse(dynamic data) async {
    if (data is! Map<String, dynamic> || data['token'] == null) {
      throw ApiException(
        (data is Map ? data['message']?.toString() : null) ??
            'Phản hồi đăng nhập không hợp lệ',
      );
    }
    final token = data['token'].toString();
    await _saveToken(token);
    final studentJson = data['student'];
    return AuthResult(
      token,
      studentJson is Map<String, dynamic> ? Student.fromJson(studentJson) : null,
    );
  }

  /// GET /api/auth/me — lấy thông tin sinh viên đang đăng nhập.
  Future<Student?> getMe() async {
    final data = await _send(
      () => _client.get(Uri.parse('$baseUrl/auth/me'), headers: _headers()),
    );
    if (data is Map<String, dynamic> && data['student'] is Map<String, dynamic>) {
      return Student.fromJson(data['student'] as Map<String, dynamic>);
    }
    return null;
  }

  /// POST /api/auth/logout
  Future<void> logout() async {
    if (isLoggedIn) {
      try {
        await _client
            .post(Uri.parse('$baseUrl/auth/logout'), headers: _headers())
            .timeout(_timeout);
      } catch (_) {
        // Bỏ qua lỗi mạng khi đăng xuất, vẫn xóa token ở máy.
      }
    }
    await clearToken();
  }

  // ------------------------------------------------------------------
  // CRUD bài viết
  // ------------------------------------------------------------------

  /// GET /api/post — danh sách bài viết.
  Future<List<Post>> getPosts() async {
    final data = await _send(
      () => _client.get(Uri.parse('$baseUrl/post'), headers: _headers()),
    );
    final list = data is List
        ? data
        : (data is Map ? (data['data'] ?? data['posts']) : null);
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Post.fromJson)
        .toList();
  }

  /// GET /api/post/{id} — chi tiết 1 bài viết.
  Future<Post> getPost(int id) async {
    final data = await _send(
      () => _client.get(Uri.parse('$baseUrl/post/$id'), headers: _headers()),
    );
    return _parsePost(data);
  }

  /// POST /api/post  Body: { title, body } — tạo bài viết mới.
  Future<Post> createPost(String title, String body) async {
    final data = await _send(
      () => _client.post(
        Uri.parse('$baseUrl/post'),
        headers: _headers(),
        body: jsonEncode({'title': title, 'body': body}),
      ),
    );
    return _parsePost(data);
  }

  /// PUT /api/post/{id}  Body: { title, body } — cập nhật bài viết.
  Future<Post> updatePost(int id, String title, String body) async {
    final data = await _send(
      () => _client.put(
        Uri.parse('$baseUrl/post/$id'),
        headers: _headers(),
        body: jsonEncode({'title': title, 'body': body}),
      ),
    );
    return _parsePost(data);
  }

  /// DELETE /api/post/{id} — xóa bài viết. Trả về thông báo của server.
  Future<String> deletePost(int id) async {
    final data = await _send(
      () => _client.delete(Uri.parse('$baseUrl/post/$id'), headers: _headers()),
    );
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return 'Đã xóa bài viết';
  }

  // ------------------------------------------------------------------
  // Tiện ích
  // ------------------------------------------------------------------

  Post _parsePost(dynamic data) {
    if (data is Map<String, dynamic>) {
      final inner = data['data'];
      if (inner is Map<String, dynamic>) return Post.fromJson(inner);
      return Post.fromJson(data);
    }
    throw ApiException('Dữ liệu bài viết không hợp lệ');
  }

  /// Gửi request, giải mã JSON và chuyển lỗi HTTP thành [ApiException].
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response res;
    try {
      res = await request().timeout(_timeout);
    } on TimeoutException {
      throw ApiException('Hết thời gian chờ máy chủ, vui lòng thử lại.');
    } catch (e) {
      throw ApiException('Lỗi kết nối: $e');
    }

    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    }

    final serverMessage = data is Map ? data['message']?.toString() : null;
    throw ApiException(
      serverMessage ?? _defaultMessage(res.statusCode),
      statusCode: res.statusCode,
    );
  }

  String _defaultMessage(int code) {
    switch (code) {
      case 400:
        return 'Dữ liệu gửi lên không hợp lệ (400).';
      case 401:
        return 'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại (401).';
      case 403:
        return 'Tài khoản đang bị khóa (403).';
      case 404:
        return 'Không tìm thấy bài viết (404).';
      case 429:
        return 'Đã vượt giới hạn số lần gọi API trong ngày (429).';
      default:
        return 'Lỗi máy chủ ($code).';
    }
  }
}
