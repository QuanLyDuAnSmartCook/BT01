import 'package:flutter/material.dart';
import '../core/responsive.dart';
import 'recipe_detail_screen.dart';
import 'home_screen.dart';
import 'explore_screen.dart';
import 'ai_screens.dart';
import 'favorites_screen.dart';
import 'meal_plan_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

const kHome = 0, kExplore = 1, kAI = 2, kFav = 3, kMeal = 4, kNoti = 5, kProfile = 6;

/// Các tab hiển thị ở thanh điều hướng dưới (điện thoại). Màn hình còn lại mở dạng trang riêng.
const mobileTabs = [kHome, kExplore, kMeal, kProfile];

final ValueNotifier<int> navIndex = ValueNotifier<int>(kHome);

Widget destPage(int i) {
  switch (i) {
    case kHome:
      return const HomeScreen();
    case kExplore:
      return const ExploreScreen();
    case kAI:
      return const AIScanScreen();
    case kFav:
      return const FavoritesScreen();
    case kMeal:
      return const MealPlanScreen();
    case kNoti:
      return const NotificationsScreen();
    default:
      return const ProfileScreen();
  }
}

void push(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

void openRecipe(BuildContext c, String id) => push(c, RecipeDetailScreen(id: id));

/// Chuyển đến một mục chính: màn hình rộng/tab → đổi tab; điện thoại → mở trang riêng.
void goDest(BuildContext c, int i) {
  if (isWide(c) || mobileTabs.contains(i)) {
    Navigator.of(c).popUntil((r) => r.isFirst);
    navIndex.value = i;
  } else {
    push(c, destPage(i));
  }
}
