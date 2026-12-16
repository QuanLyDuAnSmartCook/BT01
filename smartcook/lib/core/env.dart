import 'package:flutter/foundation.dart';

/// Cấu hình kết nối backend.
///
/// Đổi địa chỉ máy chủ khi chạy bằng `--dart-define`:
///   --dart-define=API_URL=http://192.168.1.10:8080     (điện thoại thật, cùng Wi-Fi)
///   --dart-define=USE_BACKEND=false                    (chạy dữ liệu mẫu, không cần backend)
class Env {
  static const String _url = String.fromEnvironment('API_URL');

  /// OAuth Client ID loại *Web application* của Google (dùng cho Web và làm serverClientId trên Android).
  ///   --dart-define=GOOGLE_CLIENT_ID=xxxx.apps.googleusercontent.com
  static const String googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

  /// true = dùng backend thật; false = dùng dữ liệu mẫu trong bộ nhớ.
  static const bool useBackend = bool.fromEnvironment('USE_BACKEND', defaultValue: true);

  /// Địa chỉ gốc của backend (không có /api/v1).
  static String get baseUrl {
    if (_url.isNotEmpty) return _url.endsWith('/') ? _url.substring(0, _url.length - 1) : _url;
    if (kIsWeb) return 'http://localhost:8080';
    // Máy ảo Android: 10.0.2.2 chính là máy tính đang chạy Android Studio.
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:8080';
    return 'http://localhost:8080';
  }

  static String get api => '$baseUrl/api/v1';
}
