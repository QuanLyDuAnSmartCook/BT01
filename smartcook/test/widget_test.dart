import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcook/data/mappers.dart';
import 'package:smartcook/data/models.dart';
import 'package:smartcook/state/app_state.dart';

void main() {
  test('Ánh xạ JSON công thức của backend sang model', () {
    final r = recipeFrom({
      'id': 'trung-chien',
      'name': 'Trứng chiên',
      'categoryId': 'mon-chinh',
      'colors': ['#FFE08A', '#F2A93B'],
      'difficulty': 'medium',
      'minutes': 10,
      'servings': 2,
      'rating': 4.5,
      'ratingCount': 3,
      'ingredients': [
        {'key': 'trung', 'name': 'Trứng gà', 'qty': '2 quả'},
        {'key': '', 'name': 'Muối', 'qty': '1 nhúm'},
      ],
      'steps': [
        {'title': 'Đánh trứng', 'text': 'Đánh đều', 'emoji': '🥚', 'minutes': 2},
      ],
    });
    expect(r.difficulty, Difficulty.medium);
    expect(r.mainIngredients.length, 1);
    expect(r.steps.first.minutes, 2);
    expect(toHex(r.colors.last), '#F2A93B');
  });

  test('Gợi ý món theo nguyên liệu đã xác nhận', () {
    app.recipes
      ..clear()
      ..add(recipeFrom({
        'id': 'a',
        'name': 'Trứng cà chua',
        'categoryId': 'mon-chinh',
        'ingredients': [
          {'key': 'trung', 'name': 'Trứng', 'qty': '2'},
          {'key': 'ca-chua', 'name': 'Cà chua', 'qty': '2'},
        ],
      }));
    final s = app.suggest({'trung'});
    expect(s.length, 1);
    expect(s.first.ratio, 0.5);
    expect(app.suggest({'tom'}), isEmpty);
  });

  test('absUrl ghép đường dẫn ảnh của backend', () {
    expect(absUrl(''), '');
    expect(absUrl('https://x.com/a.jpg'), 'https://x.com/a.jpg');
    expect(absUrl('/uploads/a.jpg').endsWith('/uploads/a.jpg'), isTrue);
    expect(absUrl('/uploads/a.jpg').startsWith('http'), isTrue);
  });

  test('Kho công thức chi tiết (assets/data/recipes.json) hợp lệ', () {
    final j = jsonDecode(File('assets/data/recipes.json').readAsStringSync()) as Map<String, dynamic>;
    final recipes = (j['recipes'] as List).cast<Map<String, dynamic>>();
    expect(recipes.length, greaterThanOrEqualTo(30));
    for (final r in recipes) {
      final steps = (r['steps'] as List);
      expect(steps.length, greaterThanOrEqualTo(4), reason: r['id'] as String);
      for (final i in (r['ingredients'] as List)) {
        expect(((i as Map)['qty'] as String).isNotEmpty, isTrue, reason: '${r['id']} thiếu định lượng');
      }
      final parsed = recipeFrom(r);
      expect(parsed.steps.first.title, 'Chuẩn bị nguyên liệu');
    }
  });
}
