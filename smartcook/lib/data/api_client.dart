import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/env.dart';

class ApiException implements Exception {
  final int status;
  final String code;
  final String message;
  final Map<String, dynamic>? fields;
  ApiException(this.status, this.code, this.message, [this.fields]);
  @override
  String toString() => message;
}

/// Gọi REST API của SmartCook backend (shelf). Tự gắn token và tự làm mới khi hết hạn.
class ApiClient {
  ApiClient(this.baseUrl);
  final String baseUrl;
  String? _access;
  String? _refresh;

  bool get hasSession => _refresh != null;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _access = p.getString('access');
    _refresh = p.getString('refresh');
  }

  Future<void> _save(Map<String, dynamic> r) async {
    _access = r['accessToken'] as String?;
    _refresh = r['refreshToken'] as String?;
    final p = await SharedPreferences.getInstance();
    if (_access != null) await p.setString('access', _access!);
    if (_refresh != null) await p.setString('refresh', _refresh!);
  }

  Future<void> clear() async {
    _access = null;
    _refresh = null;
    final p = await SharedPreferences.getInstance();
    await p.remove('access');
    await p.remove('refresh');
  }

  Future<dynamic> _send(String method, String path,
      {Object? body, Map<String, String>? query, bool retry = true}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final req = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json';
    if (_access != null) req.headers['Authorization'] = 'Bearer $_access';
    if (body != null) req.body = jsonEncode(body);
    return _finish(req, () => _send(method, path, body: body, query: query, retry: false), retry);
  }

  Future<dynamic> _finish(http.BaseRequest req, Future<dynamic> Function() again, bool retry) async {
    http.Response res;
    try {
      res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 20)));
    } on TimeoutException {
      throw ApiException(0, 'timeout', 'Máy chủ phản hồi quá chậm. Vui lòng thử lại.');
    } catch (e) {
      debugPrint('API lỗi mạng: $e');
      throw ApiException(0, 'network',
          'Không kết nối được máy chủ ($baseUrl). Hãy bật backend (docker compose up) hoặc chạy app ở chế độ dữ liệu mẫu (--dart-define=USE_BACKEND=false).');
    }
    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        data = null;
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return data;
    final err = (data is Map ? data['error'] : null) as Map?;
    // Access token hết hạn -> làm mới 1 lần rồi gọi lại.
    if (res.statusCode == 401 && retry && _refresh != null && err?['code'] == 'token_invalid') {
      if (await _refreshTokens()) return again();
    }
    final details = err?['details'];
    throw ApiException(
      res.statusCode,
      (err?['code'] ?? 'error').toString(),
      (err?['message'] ?? 'Có lỗi xảy ra (${res.statusCode}).').toString(),
      details is Map ? (details['fields'] as Map?)?.cast<String, dynamic>() : null,
    );
  }

  Future<bool> _refreshTokens() async {
    try {
      final r = await http.post(Uri.parse('$baseUrl/auth/refresh'),
          headers: {'Content-Type': 'application/json'}, body: jsonEncode({'refreshToken': _refresh}));
      if (r.statusCode != 200) {
        await clear();
        return false;
      }
      await _save(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
      return true;
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> _map(dynamic v) => (v as Map).cast<String, dynamic>();
  List<Map<String, dynamic>> _list(dynamic v) => (v as List).map((e) => _map(e)).toList();

  // ---------- Xác thực ----------
  Future<Map<String, dynamic>> login(String email, String password) async {
    final r = _map(await _send('POST', '/auth/login', body: {'email': email, 'password': password}));
    await _save(r);
    return _map(r['user']);
  }

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final r = _map(await _send('POST', '/auth/register', body: {'name': name, 'email': email, 'password': password}));
    await _save(r);
    return _map(r['user']);
  }

  Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final r = _map(await _send('POST', '/auth/google', body: {'idToken': idToken}));
    await _save(r);
    return _map(r['user']);
  }

  Future<void> resetPassword(String token, String password) =>
      _send('POST', '/auth/reset-password', body: {'token': token, 'password': password});

  Future<void> changePassword(String current, String next) =>
      _send('POST', '/auth/change-password', body: {'currentPassword': current, 'newPassword': next});

  Future<Map<String, dynamic>> me() async => _map(_map(await _send('GET', '/auth/me'))['user']);

  Future<void> logout() async {
    try {
      if (_refresh != null) await _send('POST', '/auth/logout', body: {'refreshToken': _refresh}, retry: false);
    } catch (_) {
      // bỏ qua: dù lỗi vẫn xóa phiên cục bộ
    } finally {
      await clear();
    }
  }

  /// Trả về devResetLink (chỉ có khi backend chạy development và chưa cấu hình SMTP).
  Future<String?> forgotPassword(String email) async {
    final r = await _send('POST', '/auth/forgot-password', body: {'email': email});
    return r is Map ? r['devResetLink'] as String? : null;
  }

  Future<Map<String, dynamic>> updateMe({String? name, String? avatar, List<String>? diets}) async {
    final r = await _send('PATCH', '/me', body: {
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (diets != null) 'diets': diets,
    });
    return _map(_map(r)['user']);
  }

  // ---------- Danh mục & công thức ----------
  Future<List<Map<String, dynamic>>> categories() async => _list(_map(await _send('GET', '/categories'))['items']);

  Future<Map<String, dynamic>> createCategory(String name, String emoji, String color) async =>
      _map(await _send('POST', '/categories', body: {'name': name, 'emoji': emoji, 'color': color}));

  Future<void> updateCategory(String id, String name, String emoji) =>
      _send('PATCH', '/categories/$id', body: {'name': name, 'emoji': emoji});

  Future<void> deleteCategory(String id) => _send('DELETE', '/categories/$id');

  /// Lấy toàn bộ công thức (tự đọc nhiều trang).
  Future<List<Map<String, dynamic>>> allRecipes() async {
    final out = <Map<String, dynamic>>[];
    var page = 1;
    while (true) {
      final r = _map(await _send('GET', '/recipes', query: {'page': '$page', 'limit': '100', 'sort': 'newest'}));
      out.addAll(_list(r['items']));
      final totalPages = (r['totalPages'] as num?)?.toInt() ?? 1;
      if (page >= totalPages) break;
      page++;
    }
    return out;
  }

  Future<Map<String, dynamic>> recipe(String id, {bool countView = true}) async => _map(
      _map(await _send('GET', '/recipes/$id', query: countView ? null : {'view': '0'}))['recipe']);

  Future<Map<String, dynamic>> createRecipe(Map<String, dynamic> body) async =>
      _map(_map(await _send('POST', '/recipes', body: body))['recipe']);

  Future<Map<String, dynamic>> updateRecipe(String id, Map<String, dynamic> body) async =>
      _map(_map(await _send('PUT', '/recipes/$id', body: body))['recipe']);

  Future<void> deleteRecipe(String id) => _send('DELETE', '/recipes/$id');

  // ---------- Yêu thích ----------
  Future<List<String>> favoriteIds() async =>
      ((_map(await _send('GET', '/me/favorite-ids'))['ids']) as List).map((e) => e.toString()).toList();

  Future<bool> toggleFavorite(String id) async =>
      _map(await _send('POST', '/me/favorites/$id/toggle'))['favorited'] == true;

  // ---------- Thực đơn ----------
  Future<List<Map<String, dynamic>>> meals(String from, String to) async =>
      _list(_map(await _send('GET', '/me/meals', query: {'from': from, 'to': to}))['items']);

  Future<Map<String, dynamic>> addMeal(String date, int slot, String recipeId) async =>
      _map(_map(await _send('POST', '/me/meals', body: {'date': date, 'slot': slot, 'recipeId': recipeId}))['meal']);

  Future<void> removeMeal(String id) => _send('DELETE', '/me/meals/$id');

  // ---------- Đánh giá & bình luận ----------
  Future<List<Map<String, dynamic>>> comments(String recipeId) async =>
      _list(_map(await _send('GET', '/recipes/$recipeId/comments', query: {'limit': '100'}))['items']);

  Future<Map<String, dynamic>> addComment(String recipeId, int stars, String text) async =>
      _map(_map(await _send('POST', '/recipes/$recipeId/comments', body: {'stars': stars, 'text': text}))['comment']);

  // ---------- Thông báo ----------
  Future<List<Map<String, dynamic>>> notifications() async =>
      _list(_map(await _send('GET', '/me/notifications', query: {'limit': '50'}))['items']);

  Future<void> readAllNotifications() => _send('POST', '/me/notifications/read-all');
  Future<void> readNotification(String id) => _send('POST', '/me/notifications/$id/read');

  // ---------- AI ----------
  /// Nhận diện nguyên liệu từ ảnh (gửi base64 nên chạy được cả Web lẫn Android).
  Future<Map<String, dynamic>> recognize(Uint8List bytes) async =>
      _map(await _send('POST', '/ai/recognize', body: {'imageBase64': base64Encode(bytes)}));

  Future<void> confirmSuggest(List<String> keys, String? recognitionId) => _send('POST', '/ai/suggest', body: {
        'ingredients': keys,
        if (recognitionId != null) 'recognitionId': recognitionId,
      });

  // ---------- Tải ảnh ----------
  /// Tải ảnh lên (multipart) -> trả về đường dẫn dạng /uploads/xxx.jpg.
  Future<String> uploadImage(Uint8List bytes, String filename) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/uploads'));
    req.headers['Accept'] = 'application/json';
    if (_access != null) req.headers['Authorization'] = 'Bearer $_access';
    req.files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    final r = _map(await _finish(req, () => uploadImage(bytes, filename), true));
    return (r['path'] ?? r['url'] ?? '').toString();
  }

  Future<String> fetchRecipeImage(String id) async {
    final r = _map(await _send('POST', '/admin/recipes/$id/fetch-image'));
    return (r['imageUrl'] ?? '').toString();
  }

  // ---------- Quản trị ----------
  Future<Map<String, dynamic>> adminStats() async => _map(await _send('GET', '/admin/stats'));

  Future<void> setRole(String id, String role) => _send('PATCH', '/admin/users/$id', body: {'role': role});

  Future<void> sendNotification(String title, String body, String? recipeId) => _send('POST', '/admin/notifications',
      body: {'title': title, 'body': body, if (recipeId != null && recipeId.isNotEmpty) 'recipeId': recipeId});

  Future<List<Map<String, dynamic>>> adminUsers() async {
    final r = _map(await _send('GET', '/admin/users', query: {'limit': '100'}));
    return _list(r['items']);
  }

  Future<void> setLocked(String id, bool locked) => _send('POST', '/admin/users/$id/${locked ? 'lock' : 'unlock'}');
}

/// Bản dùng chung cho cả ứng dụng.
final ApiClient api = ApiClient(Env.api);
