import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as gweb;
import '../core/env.dart';
import '../core/theme.dart';

/// Nút đăng nhập Google chính thức cho Flutter Web (Google Identity Services).
class GoogleSignInButton extends StatefulWidget {
  final Future<void> Function(String idToken) onToken;
  final void Function(String message) onError;
  const GoogleSignInButton({super.key, required this.onToken, required this.onError});
  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  GoogleSignIn? _g;
  StreamSubscription<GoogleSignInAccount?>? _sub;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (Env.googleClientId.isEmpty) return;
    final g = GoogleSignIn(clientId: Env.googleClientId, scopes: const ['email', 'profile']);
    _g = g;
    _sub = g.onCurrentUserChanged.listen((acc) async {
      if (acc == null) return;
      try {
        final auth = await acc.authentication;
        final t = auth.idToken;
        if (t == null || t.isEmpty) {
          widget.onError('Không lấy được mã xác thực từ Google. Kiểm tra Client ID và "Authorized JavaScript origins".');
          return;
        }
        await widget.onToken(t);
      } catch (e) {
        widget.onError('Đăng nhập Google thất bại: $e');
      }
    });
    // Khởi tạo plugin (bắt buộc trước khi vẽ nút).
    g.signInSilently().catchError((Object _) => null).whenComplete(() {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Env.googleClientId.isEmpty) {
      return OutlinedButton.icon(
        onPressed: () => widget.onError('Chưa cấu hình GOOGLE_CLIENT_ID. Xem mục "Đăng nhập Google" trong HUONG_DAN_CHAY.md.'),
        icon: const Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
        label: Text('Tiếp tục với Google', style: tx(15, w: FontWeight.w600)),
      );
    }
    if (!_ready) return const SizedBox(height: 44, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    return SizedBox(height: 48, child: Center(child: gweb.renderButton()));
  }
}
