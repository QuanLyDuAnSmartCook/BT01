import 'package:flutter/material.dart';
import '../core/env.dart';
import 'models.dart';

/// Đường dẫn ảnh backend trả về dạng /uploads/xxx.jpg -> URL đầy đủ.
String absUrl(String u) {
  if (u.isEmpty) return '';
  if (u.startsWith('http://') || u.startsWith('https://')) return u;
  return '${Env.baseUrl}${u.startsWith('/') ? '' : '/'}$u';
}

/// Chuyển JSON của backend thành các model của giao diện.
Color hexColor(Object? v, Color fallback) {
  if (v is! String) return fallback;
  var s = v.trim().replaceFirst('#', '');
  if (s.length == 6) s = 'FF$s';
  final n = int.tryParse(s, radix: 16);
  return n == null || s.length != 8 ? fallback : Color(n);
}

String toHex(Color c) {
  // ignore: deprecated_member_use
  final rgb = c.value & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

Difficulty difficultyOf(Object? v) => switch (v) {
      'medium' => Difficulty.medium,
      'hard' => Difficulty.hard,
      _ => Difficulty.easy,
    };

String difficultyCode(Difficulty d) => switch (d) {
      Difficulty.easy => 'easy',
      Difficulty.medium => 'medium',
      Difficulty.hard => 'hard',
    };

UserRole roleOf(Object? v) => switch (v) {
      'admin' => UserRole.admin,
      'creator' => UserRole.creator,
      _ => UserRole.learner,
    };

String roleCode(UserRole r) => switch (r) {
      UserRole.admin => 'admin',
      UserRole.creator => 'creator',
      UserRole.learner => 'learner',
    };

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
int _int(Object? v, [int d = 0]) => v is num ? v.toInt() : (int.tryParse('$v') ?? d);
String _str(Object? v, [String d = '']) => v is String ? v : d;

AppUser userFrom(Map<String, dynamic> j) => AppUser(
      id: _str(j['id']),
      name: _str(j['name']),
      email: _str(j['email']),
      role: roleOf(j['role']),
      avatar: _str(j['avatar'], '🧑‍🍳').isEmpty ? '🧑‍🍳' : absUrl(_str(j['avatar'], '🧑‍🍳')),
      diets: ((j['diets'] as List?) ?? const []).map((e) => e.toString()).toSet(),
      locked: j['locked'] == true,
      joined: _date(j['joinedAt']),
    );

Category categoryFrom(Map<String, dynamic> j) => Category(
      _str(j['id']),
      _str(j['name']),
      _str(j['emoji'], '🍽️'),
      hexColor(j['color'], const Color(0xFFFFEBE2)),
    );

const _fallbackColors = [Color(0xFFFFB98A), Color(0xFFE4572E)];

List<Color> colorsFrom(Object? v) {
  if (v is List && v.length >= 2) {
    return [hexColor(v[0], _fallbackColors[0]), hexColor(v[1], _fallbackColors[1])];
  }
  return _fallbackColors;
}

/// Dùng cho cả bản tóm tắt (danh sách) lẫn bản chi tiết (có steps, tips).
Recipe recipeFrom(Map<String, dynamic> j) => Recipe(
      id: _str(j['id']),
      name: _str(j['name']),
      categoryId: _str(j['categoryId']),
      emoji: _str(j['emoji'], '🍽️'),
      colors: colorsFrom(j['colors']),
      description: _str(j['description']),
      minutes: _int(j['minutes'], 30),
      servings: _int(j['servings'], 2),
      difficulty: difficultyOf(j['difficulty']),
      rating: (j['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: _int(j['ratingCount']),
      views: _int(j['views']),
      isNew: j['isNew'] == true,
      ingredients: ((j['ingredients'] as List?) ?? const []).map(_ingFrom).toList(),
      steps: stepsFrom(j['steps']),
      tips: ((j['tips'] as List?) ?? const []).map((e) => e.toString()).toList(),
      videoUrl: _str(j['videoUrl']),
      videoSeconds: _int(j['videoSeconds']),
      source: _str(j['source']),
      imageUrl: absUrl(_str(j['imageUrl'])),
      imageCredit: _str(j['imageCredit']),
      updated: _date(j['updatedAt']),
    );

RIng _ingFrom(Object? raw) {
  final e = raw as Map;
  return RIng(_str(e['key']), _str(e['name']), _str(e['qty']));
}

CookStep _stepFrom(Object? raw) {
  final e = raw as Map;
  final emoji = _str(e['emoji']);
  return CookStep(_str(e['title']), _str(e['text']), emoji.isEmpty ? '👩‍🍳' : emoji, _int(e['minutes']), absUrl(_str(e['imageUrl'])));
}

List<CookStep> stepsFrom(Object? v) => ((v as List?) ?? const []).map(_stepFrom).toList();

/// Body gửi lên khi tạo / sửa công thức.
Map<String, dynamic> recipeBody(Recipe r) => {
      'name': r.name,
      'categoryId': r.categoryId,
      'emoji': r.emoji,
      'colors': [toHex(r.colors.first), toHex(r.colors.last)],
      'description': r.description,
      'minutes': r.minutes,
      'servings': r.servings,
      'difficulty': difficultyCode(r.difficulty),
      'videoUrl': r.videoUrl,
      'videoSeconds': r.videoSeconds,
      'source': r.source,
      'imageUrl': _rel(r.imageUrl),
      'isNew': r.isNew,
      'ingredients': [
        for (final i in r.ingredients) {'name': i.name, 'qty': i.qty, if (i.key.isNotEmpty) 'key': i.key},
      ],
      'steps': [
        for (final s in r.steps) {'title': s.title, 'text': s.text, 'emoji': s.emoji, 'minutes': s.minutes, 'imageUrl': _rel(s.imageUrl)},
      ],
      'tips': r.tips,
    };

Comment commentFrom(Map<String, dynamic> j) => Comment(
      _str(j['user'], 'Người dùng'),
      _str(j['avatar'], '🧑‍🍳').isEmpty ? '🧑‍🍳' : _str(j['avatar'], '🧑‍🍳'),
      _str(j['text']),
      _int(j['stars']),
      _date(j['date']) ?? DateTime.now(),
    );

AppNotification notificationFrom(Map<String, dynamic> j) => AppNotification(
      _str(j['id']),
      _str(j['title']),
      _str(j['body']),
      _str(j['when']),
      (j['recipeId'] is String && (j['recipeId'] as String).isNotEmpty) ? j['recipeId'] as String : null,
      read: j['read'] == true,
    );

MealEntry mealFrom(Map<String, dynamic> j) {
  final d = DateTime.tryParse(_str(j['date'])) ?? DateTime.now();
  return MealEntry(_str(j['id']), DateTime(d.year, d.month, d.day), '${_int(j['slot'])}', _str(j['recipeId']));
}

/// Khi gửi lên backend: ảnh của chính máy chủ giữ dạng /uploads/..., ảnh ngoài giữ nguyên URL.
String _rel(String u) {
  final base = Env.baseUrl;
  return u.startsWith('$base/') ? u.substring(base.length) : u;
}
