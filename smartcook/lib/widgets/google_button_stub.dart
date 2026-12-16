import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/env.dart';
import '../core/theme.dart';

/// Nút "Tiếp tục với Google" cho Android/iOS. Lấy idToken rồi gọi [onToken].
class GoogleSignInButton extends StatefulWidget {
  final Future<void> Function(String idToken) onToken;
  final void Function(String message) onError;
  const GoogleSignInButton({super.key, required this.onToken, required this.onError});
  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _busy = false;

  Future<void> _tap() async {
    if (Env.googleClientId.isEmpty) {
      widget.onError('Chưa cấu hình GOOGLE_CLIENT_ID. Xem mục "Đăng nhập Google" trong HUONG_DAN_CHAY.md.');
      return;
    }
    setState(() => _busy = true);
    try {
      final g = GoogleSignIn(scopes: const ['email', 'profile'], serverClientId: Env.googleClientId);
      await g.signOut(); // luôn cho chọn lại tài khoản
      final acc = await g.signIn();
      if (acc == null) return; // người dùng hủy
      final auth = await acc.authentication;
      final token = auth.idToken;
      if (token == null || token.isEmpty) {
        widget.onError('Không lấy được mã xác thực từ Google. Kiểm tra SHA-1 và Client ID trên Google Cloud.');
        return;
      }
      await widget.onToken(token);
    } catch (e) {
      widget.onError('Đăng nhập Google thất bại: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: _busy ? null : _tap,
        icon: _busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
        label: Text('Tiếp tục với Google', style: tx(15, w: FontWeight.w600)),
      );
}
