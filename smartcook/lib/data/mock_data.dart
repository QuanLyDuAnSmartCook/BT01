import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../core/responsive.dart';
import 'mappers.dart';
import 'models.dart';

/// Dữ liệu mẫu (chỉ dùng cho giai đoạn Frontend – sẽ thay bằng API ở bước tích hợp).
class MockData {
  static const warm = [Color(0xFFFFB98A), Color(0xFFE4572E)];
  static const green = [Color(0xFFBDE8A6), Color(0xFF2E8B57)];
  static const yellow = [Color(0xFFFFE08A), Color(0xFFF2A93B)];
  static const red = [Color(0xFFFFA6A6), Color(0xFFD64545)];
  static const brown = [Color(0xFFE8C4A0), Color(0xFF9C5B2E)];
  static const pink = [Color(0xFFFFC2D6), Color(0xFFE0568B)];
  static const teal = [Color(0xFF9EE0D6), Color(0xFF1F8A7E)];

  /// Danh sách nguyên liệu AI hỗ trợ.
  static const supported = [
    Ing('trung', 'Trứng gà', '🥚'),
    Ing('ca-chua', 'Cà chua', '🍅'),
    Ing('hanh-tay', 'Hành tây', '🧅'),
    Ing('toi', 'Tỏi', '🧄'),
    Ing('ca-rot', 'Cà rốt', '🥕'),
    Ing('khoai-tay', 'Khoai tây', '🥔'),
    Ing('thit-ga', 'Thịt gà', '🍗'),
    Ing('thit-bo', 'Thịt bò', '🥩'),
    Ing('thit-heo', 'Thịt heo', '🥓'),
    Ing('tom', 'Tôm', '🦐'),
    Ing('ca', 'Cá', '🐟'),
    Ing('dau-hu', 'Đậu hũ', '⬜'),
    Ing('rau-muong', 'Rau muống', '🥬'),
    Ing('hanh-la', 'Hành lá', '🌱'),
    Ing('ot', 'Ớt', '🌶️'),
    Ing('gung', 'Gừng', '🌿'),
    Ing('chanh', 'Chanh', '🍋'),
    Ing('bo', 'Bơ', '🥑'),
    Ing('gao', 'Gạo / cơm', '🍚'),
    Ing('sua', 'Sữa', '🥛'),
    Ing('dua-leo', 'Dưa leo', '🥒'),
    Ing('thom', 'Dứa (thơm)', '🍍'),
    Ing('nam', 'Nấm', '🍄'),
  ];

  static Ing? ing(String key) {
    for (final i in supported) {
      if (i.key == key) return i;
    }
    return null;
  }

  /// Tự gán key nguyên liệu AI theo tên (dùng khi quản trị viên nhập công thức).
  static String keyFor(String name) {
    final n = fold(name);
    for (final i in supported) {
      final base = i.name.split(RegExp(r' [\(/]')).first;
      if (n.contains(fold(base))) return i.key;
    }
    return '';
  }

  static List<Category> _cats = [];
  static List<Recipe> _recipes = [];

  /// Đọc kho công thức chi tiết từ assets/data/recipes.json (dùng ở chế độ không có backend).
  static Future<void> load() async {
    if (_recipes.isNotEmpty) return;
    final j = jsonDecode(await rootBundle.loadString('assets/data/recipes.json')) as Map<String, dynamic>;
    _cats = [for (final c in (j['categories'] as List)) categoryFrom((c as Map).cast<String, dynamic>())];
    _recipes = [for (final r in (j['recipes'] as List)) _fromAsset((r as Map).cast<String, dynamic>())];
  }

  static Recipe _fromAsset(Map<String, dynamic> r) {
    final count = 8 + (r['id'] as String).codeUnits.fold<int>(0, (a, b) => (a + b) % 40);
    final q = Uri.encodeQueryComponent((r['videoQuery'] as String?) ?? 'cách nấu ${r['name']}');
    final base = recipeFrom(r);
    return Recipe(
      id: base.id,
      name: base.name,
      categoryId: base.categoryId,
      emoji: base.emoji,
      colors: base.colors,
      description: base.description,
      minutes: base.minutes,
      servings: base.servings,
      difficulty: base.difficulty,
      rating: (r['rating'] as num?)?.toDouble() ?? 4.4,
      ratingCount: count,
      views: 200 + count * 37,
      isNew: base.isNew,
      ingredients: base.ingredients,
      steps: base.steps,
      tips: base.tips,
      videoUrl: 'https://www.youtube.com/results?search_query=$q',
      source: 'Liên kết tìm video hướng dẫn trên YouTube',
    );
  }

  static List<Category> categories() => [..._cats];
  static List<Recipe> recipes() => [..._recipes];

  static List<AppUser> users() {
    final n = DateTime.now();
    DateTime ago(int d) => n.subtract(Duration(days: d));
    return [
      AppUser(id: 'u1', name: 'Minh Anh', email: 'hoc@smartcook.vn', avatar: '👩‍🍳', joined: ago(40), diets: {'Món truyền thống'}),
      AppUser(id: 'u2', name: 'Quản trị SmartCook', email: 'admin@smartcook.vn', role: UserRole.admin, avatar: '🧑‍💼', joined: ago(120)),
      AppUser(id: 'u3', name: 'Bếp trưởng Hoa', email: 'nd@smartcook.vn', role: UserRole.creator, avatar: '👩‍🍳', joined: ago(90)),
      AppUser(id: 'u4', name: 'Quốc Bảo', email: 'bao.quoc@gmail.com', avatar: '🧔', joined: ago(21)),
      AppUser(id: 'u5', name: 'Thu Hà', email: 'thuha@gmail.com', avatar: '👩', joined: ago(14)),
      AppUser(id: 'u6', name: 'Gia Huy', email: 'giahuy@gmail.com', avatar: '👦', joined: ago(9), locked: true),
      AppUser(id: 'u7', name: 'Ngọc Trâm', email: 'ngoctram@gmail.com', avatar: '👧', joined: ago(5)),
      AppUser(id: 'u8', name: 'Đức Thịnh', email: 'thinh.duc@gmail.com', avatar: '🧑', joined: ago(2)),
    ];
  }

  static List<AppNotification> notifications() => [
        AppNotification('n1', 'Công thức mới: Trứng chiên cà chua', 'Món nhà quen thuộc nấu xong trong 15 phút, xem ngay hướng dẫn từng bước.', '10 phút trước', 'trung-ca-chua'),
        AppNotification('n2', 'Bài hướng dẫn mới: Canh chua cá lóc', 'Video và các bước chế biến đã được cập nhật.', '2 giờ trước', 'canh-chua'),
        AppNotification('n3', 'Công thức mới: Gỏi cuốn tôm thịt', 'Thêm video hướng dẫn cuốn gỏi cuốn đẹp, không rách.', 'Hôm qua', 'goi-cuon', read: true),
        AppNotification('n4', 'Cập nhật: Phở bò Hà Nội', 'Bổ sung lưu ý về cách ninh nước dùng trong vắt.', '2 ngày trước', 'pho-bo', read: true),
      ];

  static List<MealEntry> meals() {
    final t = dayOnly(DateTime.now());
    final tm = t.add(const Duration(days: 1));
    return [
      MealEntry('m1', t, '0', 'trung-ca-chua'),
      MealEntry('m2', t, '1', 'com-chien'),
      MealEntry('m3', t, '2', 'canh-chua'),
      MealEntry('m4', tm, '1', 'thit-kho'),
      MealEntry('m5', tm, '2', 'rau-muong'),
    ];
  }

  static Map<String, List<Comment>> comments() {
    final n = DateTime.now();
    return {
      'pho-bo': [
        Comment('Quốc Bảo', '🧔', 'Nước dùng rất thơm, làm theo từng bước dễ hiểu. Gia đình mình rất thích!', 5, n.subtract(const Duration(days: 3))),
        Comment('Thu Hà', '👩', 'Mình ninh thêm 30 phút cho xương mềm hơn, kết quả tuyệt vời.', 5, n.subtract(const Duration(days: 8))),
      ],
      'goi-cuon': [
        Comment('Ngọc Trâm', '👧', 'Video quay rõ ràng, cuốn lần đầu mà không bị rách.', 5, n.subtract(const Duration(days: 1))),
        Comment('Đức Thịnh', '🧑', 'Nước chấm hơi ngọt, lần sau mình giảm đường.', 4, n.subtract(const Duration(days: 5))),
      ],
      'thit-kho': [
        Comment('Thu Hà', '👩', 'Thịt mềm, nước màu đẹp. Nhớ dùng nước dừa tươi nhé!', 5, n.subtract(const Duration(days: 2))),
      ],
    };
  }

  static const weeklyViews = [820, 940, 760, 1120, 1380, 1650, 1490];
}
