import 'package:flutter/material.dart';

enum Difficulty { easy, medium, hard }

extension DifficultyX on Difficulty {
  String get label => switch (this) {
        Difficulty.easy => 'Dễ',
        Difficulty.medium => 'Trung bình',
        Difficulty.hard => 'Khó',
      };
  Color get color => switch (this) {
        Difficulty.easy => const Color(0xFF2E8B57),
        Difficulty.medium => const Color(0xFFF2A93B),
        Difficulty.hard => const Color(0xFFE4572E),
      };
}

enum UserRole { learner, creator, admin }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.learner => 'Người học',
        UserRole.creator => 'Người tạo nội dung',
        UserRole.admin => 'Quản trị viên',
      };
}

class Category {
  String id;
  String name;
  String emoji;
  Color color;
  Category(this.id, this.name, this.emoji, this.color);
}

/// Nguyên liệu AI hỗ trợ nhận diện (giới hạn theo ràng buộc C4).
class Ing {
  final String key;
  final String name;
  final String emoji;
  const Ing(this.key, this.name, this.emoji);
}

/// Nguyên liệu trong công thức. key rỗng = gia vị / nguyên liệu không thuộc danh sách AI.
class RIng {
  final String key;
  final String name;
  final String qty;
  const RIng(this.key, this.name, this.qty);
}

class CookStep {
  final String title;
  final String text;
  final String emoji;
  final int minutes;
  final String imageUrl;
  const CookStep(this.title, this.text, this.emoji, [this.minutes = 0, this.imageUrl = '']);
}

class Comment {
  final String user;
  final String avatar;
  final String text;
  final int stars;
  final DateTime date;
  const Comment(this.user, this.avatar, this.text, this.stars, this.date);
}

class Recipe {
  String id;
  String name;
  String categoryId;
  String emoji;
  List<Color> colors;
  String description;
  int minutes;
  int servings;
  Difficulty difficulty;
  double rating;
  int ratingCount;
  int views;
  bool isNew;
  List<RIng> ingredients;
  List<CookStep> steps;
  List<String> tips;
  String videoUrl;
  int videoSeconds;
  String source;
  String imageUrl;
  String imageCredit;
  DateTime updated;

  Recipe({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.emoji,
    required this.colors,
    this.description = '',
    required this.minutes,
    required this.servings,
    required this.difficulty,
    this.rating = 0,
    this.ratingCount = 0,
    this.views = 0,
    this.isNew = false,
    required this.ingredients,
    required this.steps,
    this.tips = const [],
    this.videoUrl = '',
    this.videoSeconds = 0,
    this.source = '',
    this.imageUrl = '',
    this.imageCredit = '',
    DateTime? updated,
  }) : updated = updated ?? DateTime.now();

  Color get accent => colors.last;
  List<RIng> get mainIngredients => ingredients.where((e) => e.key.isNotEmpty).toList();
}

class AppUser {
  String id;
  String name;
  String email;
  String password;
  UserRole role;
  String avatar;
  Set<String> diets;
  bool locked;
  DateTime joined;
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.password = '123456',
    this.role = UserRole.learner,
    this.avatar = '🧑‍🍳',
    Set<String>? diets,
    this.locked = false,
    DateTime? joined,
  })  : diets = diets ?? <String>{},
        joined = joined ?? DateTime.now();
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String when;
  final String? recipeId;
  bool read;
  AppNotification(this.id, this.title, this.body, this.when, this.recipeId, {this.read = false});
}

class MealEntry {
  final String id;
  final DateTime date;
  final String slot; // 0,1,2 -> sáng, trưa, tối (lưu dạng chuỗi chỉ số)
  final String recipeId;
  MealEntry(this.id, this.date, this.slot, this.recipeId);
  int get slotIndex => int.tryParse(slot) ?? 0;
}

class Suggestion {
  final Recipe recipe;
  final List<RIng> have;
  final List<RIng> missing;
  Suggestion(this.recipe, this.have, this.missing);
  double get ratio {
    final t = have.length + missing.length;
    return t == 0 ? 0 : have.length / t;
  }
}
