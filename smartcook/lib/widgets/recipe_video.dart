import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'common.dart';

/// Video hướng dẫn (WP S):
///  - Tệp video trực tiếp (.mp4/.webm/.mov) -> phát ngay trong app bằng video_player.
///  - Liên kết khác (YouTube, Facebook, trang web…) -> mở bằng trình duyệt/ứng dụng tương ứng.
///  - Liên kết lỗi -> thông báo rõ ràng, không làm hỏng trang.
class RecipeVideo extends StatefulWidget {
  final Recipe recipe;
  const RecipeVideo({super.key, required this.recipe});
  @override
  State<RecipeVideo> createState() => _RecipeVideoState();
}

class _RecipeVideoState extends State<RecipeVideo> {
  VideoPlayerController? _c;
  bool _ready = false;
  bool _failed = false;

  String get _url => widget.recipe.videoUrl.trim();
  bool get _isFile => RegExp(r'\.(mp4|webm|mov|m4v)(\?.*)?$', caseSensitive: false).hasMatch(_url);
  bool get _isSearch => _url.contains('youtube.com/results');

  @override
  void initState() {
    super.initState();
    if (_url.startsWith('http') && _isFile) {
      final c = VideoPlayerController.networkUrl(Uri.parse(_url));
      _c = c;
      c.initialize().then((_) {
        if (mounted) setState(() => _ready = true);
      }).catchError((Object _) {
        if (mounted) setState(() => _failed = true);
      });
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    bool ok = false;
    try {
      ok = await launchUrl(Uri.parse(_url), mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) toast(context, 'Không mở được liên kết video. Vui lòng kiểm tra đường dẫn.');
  }

  Widget _box(Widget child) => AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
          alignment: Alignment.center,
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    if (_url.isEmpty || !_url.startsWith('http')) {
      return _box(Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.videocam_off_outlined, size: 38, color: AppColors.muted),
        const SizedBox(height: 8),
        Text('Món này chưa có video', style: tx(14.5, w: FontWeight.w700)),
        Text('Bạn vẫn có thể làm theo các bước hướng dẫn bên dưới.', style: tx(12.5, color: AppColors.muted), textAlign: TextAlign.center),
      ]));
    }
    final c = _c;
    if (c != null && _ready) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: AspectRatio(
          aspectRatio: c.value.aspectRatio == 0 ? 16 / 9 : c.value.aspectRatio,
          child: Stack(alignment: Alignment.bottomCenter, children: [
            VideoPlayer(c),
            Container(
              color: Colors.black45,
              padding: const EdgeInsets.fromLTRB(4, 0, 12, 6),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                VideoProgressIndicator(c, allowScrubbing: true, colors: const VideoProgressColors(playedColor: AppColors.primary)),
                Row(children: [
                  ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: c,
                    builder: (_, v, __) => IconButton(
                      onPressed: () => setState(() => v.isPlaying ? c.pause() : c.play()),
                      icon: Icon(v.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  IconButton(tooltip: 'Mở ở cửa sổ mới', onPressed: _open, icon: const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 20)),
                ]),
              ]),
            ),
          ]),
        ),
      );
    }
    if (_failed) {
      return _box(Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline_rounded, size: 38, color: Colors.redAccent),
        const SizedBox(height: 8),
        Text('Không phát được video này', style: tx(14.5, w: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('Liên kết có thể đã hỏng hoặc định dạng không được hỗ trợ.', style: tx(12.5, color: AppColors.muted), textAlign: TextAlign.center),
        TextButton(onPressed: _open, child: const Text('Thử mở bằng trình duyệt')),
      ]));
    }
    if (_c != null && !_ready) return _box(const CircularProgressIndicator());
    // Liên kết ngoài (YouTube…): thẻ có ảnh món + nút phát.
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(fit: StackFit.expand, children: [
          FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, radius: 0, size: 96),
          Container(color: Colors.black.withOpacity(0.38)),
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              InkWell(
                onTap: _open,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: softShadow),
                  child: const Icon(Icons.play_arrow_rounded, size: 42, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 10),
              Text(_isSearch ? 'Xem video hướng dẫn trên YouTube' : 'Xem video hướng dẫn',
                  style: tx(14, w: FontWeight.w700, color: Colors.white), textAlign: TextAlign.center),
            ]),
          ),
        ]),
      ),
    );
  }
}
