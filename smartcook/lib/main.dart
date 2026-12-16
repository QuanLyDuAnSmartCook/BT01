import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'state/app_state.dart';
import 'screens/auth_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/shell.dart';
import 'screens/admin/admin_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartCookApp());
  // Khôi phục phiên đăng nhập đã lưu (nếu có) và tải dữ liệu từ backend.
  await app.restoreSession();
}

class _DragEverywhere extends MaterialScrollBehavior {
  const _DragEverywhere();
  @override
  Set<PointerDeviceKind> get dragDevices =>
      {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad, PointerDeviceKind.stylus};
}

class SmartCookApp extends StatelessWidget {
  const SmartCookApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SmartCook – Dạy nấu ăn thông minh',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        theme: AppTheme.light(),
        scrollBehavior: const _DragEverywhere(),
        home: const _Root(),
      );
}

class _Root extends StatelessWidget {
  const _Root();
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final Widget child;
          if (app.booting) {
            child = const Scaffold(key: ValueKey('boot'), body: Center(child: CircularProgressIndicator()));
          } else if (app.user == null && app.resetToken != null) {
            child = ResetPasswordScreen(key: const ValueKey('reset'), initialToken: app.resetToken!);
          } else if (app.user == null) {
            child = const AuthScreen(key: ValueKey('auth'));
          } else if (app.inAdmin) {
            child = const AdminShell(key: ValueKey('admin'));
          } else {
            child = const AppShell(key: ValueKey('shell'));
          }
          return AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: child);
        },
      );
}
