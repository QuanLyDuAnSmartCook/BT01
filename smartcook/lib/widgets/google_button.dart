// Chọn cài đặt theo nền tảng: Web dùng nút chính thức của Google Identity Services, Mobile dùng google_sign_in.
export 'google_button_stub.dart' if (dart.library.js_interop) 'google_button_web.dart';
