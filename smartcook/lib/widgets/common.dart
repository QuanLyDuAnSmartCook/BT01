import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/mappers.dart' show absUrl;
import '../data/models.dart';
import '../state/app_state.dart';
import '../screens/navigation.dart';

/// Ảnh món ăn: ưu tiên ảnh thật (imageUrl); chưa có hoặc lỗi mạng thì hiện nền gradient + emoji.
class FoodImage extends StatelessWidget {
  final String emoji;
  final List<Color> colors;
  final String imageUrl;
  final double? height;
  final double? width;
  final double radius;
  final double size;
  const FoodImage({
    super.key,
    required this.emoji,
    required this.colors,
    this.imageUrl = '',
    this.height,
    this.width,
    this.radius = 18,
    this.size = 56,
  });

  Widget _blob(double s, double o) => Container(
      width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(o)));

  Widget _fallback() => Container(
        height: height,
        width: width ?? double.infinity,
        decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Stack(children: [
          Positioned(right: -24, top: -24, child: _blob(110, 0.16)),
          Positioned(left: -30, bottom: -36, child: _blob(130, 0.11)),
          Center(child: Text(emoji, style: TextStyle(fontSize: size))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final Widget core = imageUrl.isEmpty
        ? _fallback()
        : Image.network(
            imageUrl,
            fit: BoxFit.cover,
            width: width ?? double.infinity,
            height: height,
            loadingBuilder: (c, child, p) => p == null ? child : _fallback(),
            errorBuilder: (c, e, s) => _fallback(),
          );
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: core);
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;
  final double fontSize;
  const Pill(this.text, {super.key, this.bg = AppColors.primarySoft, this.fg = AppColors.primary, this.icon, this.fontSize = 12});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: fontSize + 2, color: fg), const SizedBox(width: 4)],
          Text(text, style: tx(fontSize, w: FontWeight.w600, color: fg)),
        ]),
      );
}

class FilterPill extends StatelessWidget {
  final String label;
  final String? emoji;
  final bool selected;
  final VoidCallback onTap;
  const FilterPill({super.key, required this.label, required this.selected, required this.onTap, this.emoji});
  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.primary : Colors.white,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primary : AppColors.line, width: 1.3)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 15)), const SizedBox(width: 6)],
              Text(label, style: tx(13.5, w: FontWeight.w600, color: selected ? Colors.white : AppColors.ink)),
            ]),
          ),
        ),
      );
}

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  const StarRating(this.rating, {super.key, this.size = 16});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (i) {
        IconData ic = Icons.star_rounded;
        if (rating < i + 0.25) {
          ic = Icons.star_outline_rounded;
        } else if (rating < i + 0.75) {
          ic = Icons.star_half_rounded;
        }
        return Icon(ic, size: size, color: AppColors.amber);
      }));
}

class HeartBtn extends StatelessWidget {
  final String id;
  const HeartBtn(this.id, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) {
          final fav = app.isFav(id);
          return Material(
            color: Colors.white.withOpacity(0.94),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => app.toggleFav(id),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 20, color: fav ? AppColors.primary : AppColors.muted),
              ),
            ),
          );
        },
      );
}

class RecipeCard extends StatelessWidget {
  final Recipe r;
  final double? width;
  final double imageHeight;
  const RecipeCard(this.r, {super.key, this.width, this.imageHeight = 128});
  @override
  Widget build(BuildContext context) {
    final cat = app.categoryById(r.categoryId);
    return Container(
      width: width,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
          boxShadow: softShadow),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => openRecipe(context, r.id),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Stack(children: [
                FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, height: imageHeight, radius: 16, size: 58),
                Positioned(top: 8, right: 8, child: HeartBtn(r.id)),
                if (r.isNew)
                  Positioned(
                      top: 10,
                      left: 10,
                      child: Pill('Mới', bg: AppColors.dark, fg: Colors.white, fontSize: 11)),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 2),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(cat?.name.toUpperCase() ?? '',
                      style: tx(10.5, w: FontWeight.w700, color: AppColors.primary, height: 1.2)),
                  const SizedBox(height: 4),
                  Text(r.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: tx(15, w: FontWeight.w700, height: 1.25)),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.schedule_rounded, size: 14, color: AppColors.muted),
                    const SizedBox(width: 3),
                    Text('${r.minutes}′', style: tx(12, color: AppColors.muted)),
                    const SizedBox(width: 10),
                    Container(width: 7, height: 7, decoration: BoxDecoration(color: r.difficulty.color, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Flexible(child: Text(r.difficulty.label, overflow: TextOverflow.ellipsis, style: tx(12, color: AppColors.muted))),
                    const Spacer(),
                    const Icon(Icons.star_rounded, size: 15, color: AppColors.amber),
                    const SizedBox(width: 2),
                    Text(r.rating.toStringAsFixed(1), style: tx(12, w: FontWeight.w700)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
        child: Row(children: [
          Expanded(child: Text(title, style: hd(21))),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String message;
  final Widget? action;
  const EmptyState({super.key, required this.emoji, required this.title, required this.message, this.action});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: Text(emoji, style: const TextStyle(fontSize: 44)),
            ),
            const SizedBox(height: 18),
            Text(title, style: hd(20), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: tx(14, color: AppColors.muted), textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ]),
        ),
      );
}

class AvatarCircle extends StatelessWidget {
  final String emoji;
  final double size;
  final Color bg;
  const AvatarCircle(this.emoji, {super.key, this.size = 44, this.bg = AppColors.primarySoft});

  bool get _isUrl => emoji.startsWith('http://') || emoji.startsWith('https://') || emoji.startsWith('/uploads/');

  @override
  Widget build(BuildContext context) {
    if (_isUrl) {
      return ClipOval(
        child: Container(
          width: size,
          height: size,
          color: bg,
          child: Image.network(
            absUrl(emoji),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Center(child: Text('🧑‍🍳', style: TextStyle(fontSize: size * 0.5))),
          ),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

class Logo extends StatelessWidget {
  final bool light;
  final double size;
  const Logo({super.key, this.light = false, this.size = 22});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: size * 1.7,
          height: size * 1.7,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: light ? Colors.white : AppColors.primary, borderRadius: BorderRadius.circular(size * 0.55)),
          child: Text('🍳', style: TextStyle(fontSize: size)),
        ),
        const SizedBox(width: 10),
        Text('SmartCook', style: hd(size, color: light ? Colors.white : AppColors.ink)),
      ]);
}

class NotifBell extends StatelessWidget {
  const NotifBell({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => Stack(clipBehavior: Clip.none, children: [
          IconButton.filledTonal(
            style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.ink),
            onPressed: () => goDest(context, kNoti),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          if (app.unread > 0)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                child: Text('${app.unread}', style: tx(10, w: FontWeight.w700, color: Colors.white)),
              ),
            ),
        ]),
      );
}

void toast(BuildContext c, String msg) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}
