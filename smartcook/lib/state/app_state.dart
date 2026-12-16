import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../core/env.dart';
import '../core/responsive.dart';
import '../data/api_client.dart';
import '../data/mappers.dart';
import '../data/mock_data.dart';
import '../data/models.dart';

/// Dùng để hiện thông báo lỗi từ các tác vụ chạy nền (đồng bộ với backend).
final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Trạng thái dùng chung.
///
/// - Env.useBackend = true  : dữ liệu lấy/ghi qua backend (REST API).
/// - Env.useBackend = false : dữ liệu mẫu trong bộ nhớ (chạy không cần backend).
class AppState extends ChangeNotifier {
  AppUser? user;
  bool inAdmin = false;

  /// Đang khôi phục phiên đăng nhập khi mở app.
  bool booting = true;
  bool get live => Env.useBackend;

  final List<Category> categories = [];
  final List<Recipe> recipes = [];
  final List<AppUser> users = [];
  final List<AppNotification> notifications = [];
  final List<MealEntry> meals = [];
  final Map<String, List<Comment>> comments = {};
  final Set<String> favorites = <String>{};

  /// Mã lần nhận diện gần nhất (gửi kèm khi xác nhận nguyên liệu).
  String? lastRecognitionId;

  // Bộ lọc khám phá
  String query = '';
  String? categoryFilter;
  Difficulty? difficultyFilter;

  int _seq = 100;
  void touch() => notifyListeners();

  // ---------- Tiện ích nền ----------
  String _msg(Object e) => e is ApiException ? e.message : 'Có lỗi xảy ra, vui lòng thử lại.';

  void _report(Object e) {
    if (e is ApiException && e.status == 401 && user != null && e.code != 'invalid_credentials') {
      // Phiên hết hạn hẳn (không làm mới được) -> về màn hình đăng nhập.
      _clearLocal();
      notifyListeners();
    }
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(_msg(e))));
  }

  /// Chạy tác vụ đồng bộ ở nền; lỗi thì báo cho người dùng và (nếu có) khôi phục.
  void _bg(Future<void> Function() job, {Future<void> Function()? onFail}) {
    job().catchError((Object e) async {
      _report(e);
      if (onFail != null) {
        try {
          await onFail();
        } catch (_) {}
      }
    });
  }

  void _clearLocal() {
    user = null;
    inAdmin = false;
    if (live) {
      categories.clear();
      recipes.clear();
      users.clear();
      notifications.clear();
      meals.clear();
      comments.clear();
      favorites.clear();
    }
    query = '';
    categoryFilter = null;
    difficultyFilter = null;
  }

  // ---------- Tra cứu ----------
  Recipe? recipeById(String id) {
    for (final r in recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  Category? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  // ---------- Tải dữ liệu từ backend ----------
  Future<void> _loadAll(AppUser u) async {
    final cats = await api.categories();
    final recs = await api.allRecipes();
    final favs = await api.favoriteIds();
    final notes = await api.notifications();
    final today = dayOnly(DateTime.now());
    final ms = await api.meals(_ymd(today.subtract(const Duration(days: 30))), _ymd(today.add(const Duration(days: 30))));
    List<Map<String, dynamic>> us = const [];
    if (u.role == UserRole.admin) us = await api.adminUsers();

    categories
      ..clear()
      ..addAll(cats.map(categoryFrom));
    recipes
      ..clear()
      ..addAll(recs.map(recipeFrom));
    favorites
      ..clear()
      ..addAll(favs);
    notifications
      ..clear()
      ..addAll(notes.map(notificationFrom));
    meals
      ..clear()
      ..addAll(ms.map(mealFrom));
    users
      ..clear()
      ..addAll(us.map(userFrom));
  }

  /// Tải lại toàn bộ dữ liệu (kéo để làm mới).
  Future<void> refresh() async {
    final u = user;
    if (!live || u == null) return;
    try {
      await _loadAll(u);
      notifyListeners();
    } catch (e) {
      _report(e);
    }
  }

  /// Mở lại phiên đăng nhập đã lưu (gọi khi khởi động app).
  Future<void> restoreSession() async {
    if (!live) {
      await MockData.load();
      categories.addAll(MockData.categories());
      recipes.addAll(MockData.recipes());
      users.addAll(MockData.users());
      notifications.addAll(MockData.notifications());
      meals.addAll(MockData.meals());
      comments.addAll(MockData.comments());
      favorites.addAll({'goi-cuon', 'thit-kho', 'pho-bo'});
      booting = false;
      notifyListeners();
      return;
    }
    try {
      await api.load();
      if (api.hasSession) {
        final u = userFrom(await api.me());
        if (!u.locked) {
          await _loadAll(u);
          user = u;
        } else {
          await api.clear();
        }
      }
    } catch (_) {
      // Không có mạng / backend chưa chạy: hiện màn hình đăng nhập.
    }
    booting = false;
    notifyListeners();
  }

  /// Tải chi tiết món (các bước, mẹo) và bình luận khi mở màn hình chi tiết.
  Future<void> openRecipe(String id, {bool countView = true}) async {
    if (!live) return;
    try {
      final j = await api.recipe(id, countView: countView);
      final nr = recipeFrom(j);
      final i = recipes.indexWhere((e) => e.id == id);
      if (i >= 0) {
        recipes[i] = nr;
      } else {
        recipes.insert(0, nr);
      }
      if (j['favorited'] == true) {
        favorites.add(id);
      } else {
        favorites.remove(id);
      }
      comments[id] = (await api.comments(id)).map(commentFrom).toList();
      notifyListeners();
    } catch (e) {
      _report(e);
    }
  }

  // ---------- Xác thực ----------
  /// Mã đặt lại mật khẩu lấy từ đường dẫn trong email (…/#/reset-password?token=…).
  String? resetToken = _readResetToken();
  String? devResetLink;

  static String? _readResetToken() => tokenFromUri(Uri.base);

  static String? tokenFromUri(Uri u) {
    try {
      var t = u.queryParameters['token'];
      if (t == null || t.isEmpty) {
        final f = u.fragment;
        final i = f.indexOf('?');
        if (i >= 0 && f.contains('reset-password')) t = Uri.splitQueryString(f.substring(i + 1))['token'];
      }
      return (t == null || t.isEmpty) ? null : t;
    } catch (_) {
      return null;
    }
  }

  void dismissReset() {
    resetToken = null;
    notifyListeners();
  }

  Future<String?> resetPassword(String token, String password) async {
    if (!live) return 'Cần kết nối backend để đặt lại mật khẩu.';
    try {
      await api.resetPassword(token, password);
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> changePassword(String current, String next) async {
    if (!live) {
      final u = user;
      if (u == null) return 'Bạn cần đăng nhập.';
      if (u.password != current) return 'Mật khẩu hiện tại không đúng.';
      u.password = next;
      return null;
    }
    try {
      await api.changePassword(current, next);
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  /// Đăng nhập bằng Google: nhận idToken từ Google Sign-In, backend xác minh rồi cấp phiên.
  Future<String?> loginWithGoogle(String idToken) async {
    if (!live) return 'Đăng nhập Google cần kết nối backend (đang chạy chế độ dữ liệu mẫu).';
    try {
      return await _enter(userFrom(await api.googleLogin(idToken)));
    } catch (e) {
      return _msg(e);
    }
  }

  /// Tải ảnh đại diện từ thiết bị. Trả về (đường dẫn ảnh, lỗi).
  Future<(String?, String?)> uploadImage(Uint8List bytes, String filename) async {
    if (!live) return (null, 'Tải ảnh cần kết nối backend (đang chạy chế độ dữ liệu mẫu).');
    try {
      final path = await api.uploadImage(bytes, filename);
      return (path, null);
    } catch (e) {
      return (null, _msg(e));
    }
  }
  Future<String?> login(String email, String pass) async {
    if (!live) {
      for (final u in users) {
        if (u.email.toLowerCase() == email.toLowerCase()) {
          if (u.password != pass) return 'Mật khẩu không đúng.';
          if (u.locked) return 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.';
          user = u;
          inAdmin = false;
          notifyListeners();
          return null;
        }
      }
      return 'Email chưa được đăng ký.';
    }
    try {
      return await _enter(userFrom(await api.login(email, pass)));
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> register(String name, String email, String pass) async {
    if (!live) {
      for (final u in users) {
        if (u.email.toLowerCase() == email.toLowerCase()) return 'Email này đã được sử dụng.';
      }
      final u = AppUser(id: 'u${_seq++}', name: name, email: email, password: pass);
      users.add(u);
      user = u;
      inAdmin = false;
      notifyListeners();
      return null;
    }
    try {
      return await _enter(userFrom(await api.register(name, email, pass)));
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> _enter(AppUser u) async {
    if (u.locked) {
      await api.logout();
      return 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.';
    }
    await _loadAll(u);
    user = u;
    inAdmin = false;
    notifyListeners();
    return null;
  }

  Future<String?> forgotPassword(String email) async {
    if (!live) return null;
    try {
      devResetLink = await api.forgotPassword(email);
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  void logout() {
    if (live) {
      unawaited(api.logout());
      _clearLocal();
    } else {
      user = null;
      inAdmin = false;
    }
    notifyListeners();
  }

  void updateProfile({String? name, String? avatar, Set<String>? diets}) {
    final u = user;
    if (u == null) return;
    if (name != null) u.name = name;
    if (avatar != null) u.avatar = avatar;
    if (diets != null) u.diets = diets;
    notifyListeners();
    if (live) {
      _bg(() async {
        await api.updateMe(name: name, avatar: avatar, diets: diets?.toList());
      });
    }
  }

  // ---------- Khám phá ----------
  List<Recipe> get results {
    final q = fold(query.trim());
    return recipes.where((r) {
      if (categoryFilter != null && r.categoryId != categoryFilter) return false;
      if (difficultyFilter != null && r.difficulty != difficultyFilter) return false;
      if (q.isEmpty) return true;
      if (fold(r.name).contains(q)) return true;
      return r.ingredients.any((i) => fold(i.name).contains(q));
    }).toList();
  }

  void setFilters({String? q, String? cat, Difficulty? diff, bool resetCat = false, bool resetDiff = false}) {
    if (q != null) query = q;
    if (cat != null) categoryFilter = cat;
    if (resetCat) categoryFilter = null;
    if (diff != null) difficultyFilter = diff;
    if (resetDiff) difficultyFilter = null;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    categoryFilter = null;
    difficultyFilter = null;
    notifyListeners();
  }

  // ---------- Yêu thích ----------
  bool isFav(String id) => favorites.contains(id);
  void toggleFav(String id) {
    final had = favorites.contains(id);
    if (had) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    notifyListeners();
    if (!live) return;
    _bg(() async {
      final fav = await api.toggleFavorite(id);
      if (fav) {
        favorites.add(id);
      } else {
        favorites.remove(id);
      }
      notifyListeners();
    }, onFail: () async {
      if (had) {
        favorites.add(id);
      } else {
        favorites.remove(id);
      }
      notifyListeners();
    });
  }

  // ---------- Thực đơn ----------
  List<MealEntry> mealsOn(DateTime d, [int? slot]) =>
      meals.where((m) => sameDay(m.date, d) && (slot == null || m.slotIndex == slot)).toList();

  void addMeal(DateTime d, int slot, String recipeId) {
    if (!live) {
      meals.add(MealEntry('m${_seq++}', dayOnly(d), '$slot', recipeId));
      notifyListeners();
      return;
    }
    _bg(() async {
      final m = await api.addMeal(_ymd(dayOnly(d)), slot, recipeId);
      meals.add(mealFrom(m));
      notifyListeners();
    });
  }

  void removeMeal(String id) {
    final i = meals.indexWhere((m) => m.id == id);
    if (i < 0) return;
    final old = meals.removeAt(i);
    notifyListeners();
    if (!live) return;
    _bg(() async {
      await api.removeMeal(id);
    }, onFail: () async {
      meals.insert(i > meals.length ? meals.length : i, old);
      notifyListeners();
    });
  }

  // ---------- Đánh giá & bình luận ----------
  List<Comment> commentsOf(String id) => comments[id] ?? [];

  /// Trả về null nếu thành công, ngược lại là thông báo lỗi.
  Future<String?> addComment(String recipeId, int stars, String text) async {
    final u = user;
    if (u == null) return 'Bạn cần đăng nhập để đánh giá.';
    if (live) {
      try {
        final c = commentFrom(await api.addComment(recipeId, stars, text));
        comments.putIfAbsent(recipeId, () => []).insert(0, c);
      } catch (e) {
        return _msg(e);
      }
    } else {
      comments.putIfAbsent(recipeId, () => []).insert(0, Comment(u.name, u.avatar, text, stars, DateTime.now()));
    }
    final r = recipeById(recipeId);
    if (r != null) {
      r.rating = ((r.rating * r.ratingCount) + stars) / (r.ratingCount + 1);
      r.ratingCount += 1;
    }
    notifyListeners();
    return null;
  }

  // ---------- Thông báo ----------
  int get unread => notifications.where((n) => !n.read).length;
  void markAllRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
    if (live) _bg(api.readAllNotifications);
  }

  void markRead(AppNotification n) {
    n.read = true;
    notifyListeners();
    if (live) _bg(() => api.readNotification(n.id));
  }

  // ---------- Gợi ý món từ nguyên liệu (AI) ----------
  /// Đối chiếu nguyên liệu đã xác nhận với kho công thức đã tải về từ backend.
  List<Suggestion> suggest(Set<String> keys) {
    final out = <Suggestion>[];
    for (final r in recipes) {
      final main = r.mainIngredients;
      if (main.isEmpty) continue;
      final have = main.where((i) => keys.contains(i.key)).toList();
      if (have.isEmpty) continue;
      final missing = main.where((i) => !keys.contains(i.key)).toList();
      out.add(Suggestion(r, have, missing));
    }
    out.sort((a, b) {
      final c = b.ratio.compareTo(a.ratio);
      return c != 0 ? c : b.recipe.rating.compareTo(a.recipe.rating);
    });
    return out;
  }

  /// Gửi danh sách nguyên liệu đã xác nhận lên backend (phục vụ báo cáo độ chính xác AI).
  void reportConfirmed(Set<String> keys) {
    if (!live) return;
    final id = lastRecognitionId;
    _bg(() async {
      await api.confirmSuggest(keys.toList(), id);
    });
  }

  // ---------- Quản trị ----------
  /// Trả về null nếu thành công, ngược lại là thông báo lỗi.
  Future<String?> saveRecipe(Recipe r) async {
    if (!live) {
      final i = recipes.indexWhere((e) => e.id == r.id);
      r.updated = DateTime.now();
      if (i >= 0) {
        recipes[i] = r;
      } else {
        recipes.insert(0, r);
        notifications.insert(0, AppNotification('n${_seq++}', 'Công thức mới: ${r.name}', 'Nội dung mới vừa được đăng, xem ngay hướng dẫn chi tiết.', 'Vừa xong', r.id));
      }
      notifyListeners();
      return null;
    }
    try {
      final exists = recipes.any((e) => e.id == r.id);
      final j = exists ? await api.updateRecipe(r.id, recipeBody(r)) : await api.createRecipe(recipeBody(r));
      final nr = recipeFrom(j);
      final i = recipes.indexWhere((e) => e.id == nr.id);
      if (i >= 0) {
        recipes[i] = nr;
      } else {
        recipes.insert(0, nr);
        try {
          notifications
            ..clear()
            ..addAll((await api.notifications()).map(notificationFrom));
        } catch (_) {}
      }
      notifyListeners();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  void deleteRecipe(String id) {
    recipes.removeWhere((e) => e.id == id);
    favorites.remove(id);
    meals.removeWhere((m) => m.recipeId == id);
    notifications.removeWhere((n) => n.recipeId == id);
    notifyListeners();
    if (live) _bg(() => api.deleteRecipe(id), onFail: refresh);
  }

  void addCategory(String name, String emoji) {
    final color = AppColors0.soft[categories.length % AppColors0.soft.length];
    if (!live) {
      categories.add(Category('c${_seq++}', name, emoji, color));
      notifyListeners();
      return;
    }
    _bg(() async {
      final j = await api.createCategory(name, emoji, toHex(color));
      categories.add(categoryFrom((j['category'] as Map?)?.cast<String, dynamic>() ?? j));
      notifyListeners();
    });
  }

  void renameCategory(Category c, String name, String emoji) {
    final oldName = c.name, oldEmoji = c.emoji;
    c.name = name;
    c.emoji = emoji;
    notifyListeners();
    if (live) {
      _bg(() => api.updateCategory(c.id, name, emoji), onFail: () async {
        c.name = oldName;
        c.emoji = oldEmoji;
        notifyListeners();
      });
    }
  }

  bool deleteCategory(Category c) {
    if (recipes.any((r) => r.categoryId == c.id)) return false;
    final i = categories.indexOf(c);
    categories.remove(c);
    notifyListeners();
    if (live) {
      _bg(() => api.deleteCategory(c.id), onFail: () async {
        categories.insert(i < 0 ? 0 : i, c);
        notifyListeners();
      });
    }
    return true;
  }

  void toggleLock(AppUser u) {
    u.locked = !u.locked;
    notifyListeners();
    if (live) {
      final target = u.locked;
      _bg(() => api.setLocked(u.id, target), onFail: () async {
        u.locked = !target;
        notifyListeners();
      });
    }
  }

  // ---------- Thống kê từ API ----------
  Map<String, dynamic>? stats;
  Future<void> loadStats() async {
    if (!live) return;
    try {
      stats = await api.adminStats();
      notifyListeners();
    } catch (e) {
      _report(e);
    }
  }

  Future<String?> setRole(AppUser u, UserRole r) async {
    if (live) {
      try {
        await api.setRole(u.id, roleCode(r));
      } catch (e) {
        return _msg(e);
      }
    }
    u.role = r;
    notifyListeners();
    return null;
  }

  Future<String?> sendNotification(String title, String body, String? recipeId) async {
    if (live) {
      try {
        await api.sendNotification(title, body, recipeId);
        notifications
          ..clear()
          ..addAll((await api.notifications()).map(notificationFrom));
      } catch (e) {
        return _msg(e);
      }
    } else {
      notifications.insert(0, AppNotification('n${_seq++}', title, body, 'Vừa xong', recipeId));
    }
    notifyListeners();
    return null;
  }

  /// Tìm ảnh món thật trên Wikimedia (backend). Trả về lỗi nếu có.
  Future<String?> autoImage(Recipe r) async {
    if (!live) return 'Cần kết nối backend.';
    try {
      final path = await api.fetchRecipeImage(r.id);
      r.imageUrl = absUrl(path);
      notifyListeners();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  int get totalViews => recipes.fold(0, (a, r) => a + r.views);
  double get avgRating {
    final rated = recipes.where((r) => r.ratingCount > 0).toList();
    if (rated.isEmpty) return 0;
    return rated.fold<double>(0, (a, r) => a + r.rating) / rated.length;
  }
}

class AppColors0 {
  static const soft = [
    Color(0xFFE2F4E9), Color(0xFFFFEBE2), Color(0xFFFFF3DA), Color(0xFFFFE3EC), Color(0xFFDFF3EF), Color(0xFFEDE7FF),
  ];
}

final AppState app = AppState();
