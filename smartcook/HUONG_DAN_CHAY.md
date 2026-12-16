# SmartCook – Hướng dẫn chạy (Flutter + Backend)

App Flutter này **đã nối với backend** (`smartcook_backend`, Dart + PostgreSQL): đăng nhập thật, công thức,
yêu thích, thực đơn, đánh giá, thông báo, quản trị, và AI nhận diện nguyên liệu từ ảnh.
Chạy được trên **Android (máy ảo / điện thoại thật)** và **Web (Chrome)**.

## 0. Chọn cách chạy

| Cách | Cần backend? | Dùng khi |
|---|---|---|
| **A. Có backend** (mặc định) | Có (Docker hoặc Dart + PostgreSQL) | Demo đầy đủ, dữ liệu lưu thật |
| **B. Dữ liệu mẫu** (`USE_BACKEND=false`) | Không | Chỉ muốn xem giao diện nhanh |

## 1. Cài môi trường (làm một lần)
1. Cài **Flutter SDK** (>= 3.19) và thêm `flutter\bin` vào PATH.
2. Cài **Android Studio** + plugin **Flutter** và **Dart**; trong SDK Manager cài Android SDK + *Command-line Tools*.
3. Chạy `flutter doctor --android-licenses` (nhấn `y`), rồi `flutter doctor` để kiểm tra.

## 2. Chạy backend (chỉ cho cách A)
Trong thư mục `smartcook_backend`:
```
docker compose up --build
```
Kiểm tra: mở `http://localhost:8080/api/v1/health` thấy `ok`. Backend tự tạo bảng và nạp dữ liệu demo.
(Không dùng Docker: xem `smartcook_backend/README.md`, mục *Chạy trực tiếp*.)

## 3. Chuẩn bị app Flutter (một lần)
Trong thư mục `smartcook`, chạy **`setup.bat`** (Windows) hoặc `./setup.sh` (macOS/Linux). Script sẽ:
1. `flutter create` để sinh thư mục `android/`, `web/` (không ghi đè `lib/`),
2. `flutter pub get`,
3. thêm quyền **INTERNET** và `usesCleartextTraffic` vào `AndroidManifest.xml` (cần để gọi API bằng http khi dev).

> Không dùng script thì tự làm tay: `flutter create --platforms=android,web --project-name smartcook .`
> rồi `flutter pub get`, rồi thêm 2 mục trên vào `android/app/src/main/AndroidManifest.xml`.

## 4. Chạy trên Android Studio
1. *File > Open* → chọn thư mục `smartcook`. Đợi Gradle/Pub xong.
2. *Tools > Device Manager > Create Device* (Pixel 7, API 34) → bật máy ảo.
3. Ở thanh trên chọn cấu hình chạy rồi bấm ▶:
   - **SmartCook (backend, may ao Android)** – máy ảo gọi `http://10.0.2.2:8080` (tự động, không cần cấu hình).
   - **SmartCook (dien thoai that - sua IP)** – sửa IP máy tính trong *Edit Configurations > Additional run args*,
     ví dụ `--dart-define=API_URL=http://192.168.1.10:8080` (điện thoại và máy tính cùng Wi-Fi; mở cổng 8080 trên tường lửa).
   - **SmartCook (du lieu mau - khong can backend)** – cách B.

Dòng lệnh tương đương:
```
flutter run                                              # máy ảo Android + backend
flutter run --dart-define=API_URL=http://192.168.1.10:8080   # điện thoại thật
flutter run --dart-define=USE_BACKEND=false              # dữ liệu mẫu
flutter run -d chrome --web-port 5000                    # web (backend tại localhost:8080)
```

## 4b. Đăng nhập bằng Google (tùy chọn nhưng đã có sẵn code)
1. Vào <https://console.cloud.google.com> → *APIs & Services → OAuth consent screen* (loại External, thêm email test của bạn).
2. *Credentials → Create credentials → OAuth client ID*:
   - **Web application**: thêm *Authorized JavaScript origins* `http://localhost:5000` (cổng chạy `flutter run -d chrome --web-port 5000`) và domain thật khi triển khai.
   - **Android** (nếu chạy trên điện thoại): package `vn.edu.hutech.smartcook`, SHA-1 lấy bằng `cd android && ./gradlew signingReport`.
3. Dán **Web client ID** vào backend: `GOOGLE_CLIENT_IDS=<web-id>,<android-id>` (file `.env` hoặc biến môi trường docker), rồi khởi động lại backend.
4. Chạy app kèm Web client ID:
```
flutter run -d chrome --web-port 5000 --dart-define=GOOGLE_CLIENT_ID=<web-id>.apps.googleusercontent.com
flutter run --dart-define=GOOGLE_CLIENT_ID=<web-id>.apps.googleusercontent.com
```
Chưa cấu hình thì nút Google hiện thông báo hướng dẫn, các cách đăng nhập khác vẫn dùng bình thường.

## 4c. Quên mật khẩu
Backend chưa cấu hình SMTP (ở chế độ development) sẽ không gửi email thật: app hiện nút **"Mở trang đặt lại mật khẩu"** dùng liên kết do backend trả về.
Khi có SMTP, người dùng bấm liên kết trong email → app mở màn hình đặt lại mật khẩu (Web: `RESET_PASSWORD_URL` trong `.env` phải trỏ đúng địa chỉ web của app).

## 5. Tài khoản demo (mật khẩu `123456`, khi backend có `SEED_DEMO=true`)
| Vai trò | Email |
|---|---|
| Người học | hoc@smartcook.vn |
| Quản trị viên | admin@smartcook.vn |
| Người tạo nội dung | nd@smartcook.vn |

## 6. Đóng gói
- Android: `flutter build apk --release --dart-define=API_URL=https://api.ten-mien-cua-ban.com`
  (bản release nên dùng HTTPS; khi đó có thể bỏ `usesCleartextTraffic`).
- Web: `flutter build web --dart-define=API_URL=https://api.ten-mien-cua-ban.com`.

## 7. Lỗi thường gặp
- **"Không kết nối được máy chủ"**: backend chưa chạy, sai IP, hoặc quên `setup` (thiếu quyền INTERNET).
  Thử mở `http://localhost:8080/api/v1/health` trên máy tính; máy ảo dùng `10.0.2.2`, **không** dùng `localhost`.
- **Điện thoại thật không vào được**: kiểm tra cùng Wi-Fi, IP đúng (`ipconfig`), tường lửa cho phép cổng 8080.
- **Không thấy thiết bị Android**: thư mục `android/` chưa được tạo → chạy `setup.bat`.
- **Nhận diện ảnh luôn ra kết quả giống nhau**: backend chưa có `GEMINI_API_KEY` nên dùng bộ giả lập (`provider: mock`).
- **Món chưa có ảnh thật (chỉ hiện biểu tượng)**: backend cần Internet để tự lấy ảnh từ Wikimedia lúc khởi động (xem log `[IMAGE]`). Có thể bấm *Quản trị → Sửa công thức → Tự tìm ảnh thật* hoặc tải ảnh lên.
- **Gõ tiếng Việt có dấu bị mất chữ trên Chrome (Telex/Unikey)**: cập nhật Flutter (`flutter upgrade`), trong Unikey bỏ chọn *"Sử dụng clipboard cho Unicode"* và chọn bảng mã Unicode; hoặc dùng bộ gõ Vietnamese Telex có sẵn của Windows. Nếu vẫn lỗi hãy chạy `flutter run -d chrome --web-renderer html`.
- **Font/emoji hiển thị lạ lần đầu**: cần Internet để `google_fonts` tải font.
- Gradle tải chậm lần build Android đầu tiên là bình thường.
