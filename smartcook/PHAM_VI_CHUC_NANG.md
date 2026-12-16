# Đối chiếu giao diện với phạm vi SmartCook (BT01/BT02/WBS)

## In-Scope – 18 hạng mục và phần giao diện đã làm
| # | Hạng mục | Màn hình / WP liên quan |
|---|---|---|
| 1 | Đăng ký, đăng nhập, đăng xuất, đặt lại mật khẩu | `auth_screen.dart`, đăng xuất ở Tài khoản (WP O) |
| 2 | Quản lý tài khoản: thông tin, ảnh đại diện, sở thích ăn uống | `profile_screen.dart` – EditProfile (WP O) |
| 3 | Quản lý danh mục | Chip danh mục ở Trang chủ/Khám phá; tab *Danh mục* trong quản trị (WP Q, T) |
| 4 | Kho công thức (tên, hình, nguyên liệu, định lượng, cách làm) | `recipe_detail_screen.dart`, form công thức quản trị (WP R, T) |
| 5 | Video hướng dẫn | `VideoPlayerMock`, báo "chưa có video", quản trị nhập link + nguồn (WP S) |
| 6 | Hướng dẫn từng bước kèm ảnh | Tab *Cách làm* và `cook_mode_screen.dart` (WP R) |
| 7 | AI nhận diện nguyên liệu (camera/tải ảnh, người dùng sửa kết quả) | `ai_screens.dart`: Scan → Xác nhận/sửa (WP Y) |
| 8 | AI gợi ý món từ kho công thức | `SuggestionScreen` – % phù hợp, nguyên liệu thiếu (WP AA) |
| 9 | Tìm kiếm & lọc theo danh mục, độ khó | `explore_screen.dart` (WP Q) |
| 10 | Món yêu thích: lưu, xem, xóa | `favorites_screen.dart`, nút ♥ (WP AC) |
| 11 | Đánh giá & bình luận | Tab *Đánh giá* trong chi tiết món (WP AG) |
| 12 | Thực đơn theo ngày / tuần | `meal_plan_screen.dart` (WP AE) |
| 13 | Quản trị nội dung (thêm/sửa/xóa công thức, video) | `admin_content.dart` (WP T) |
| 14 | Quản lý người dùng (xem, khóa/mở khóa) | `admin_users.dart` (WP T) |
| 15 | Thống kê & báo cáo | `AdminDashboard` (WP AK) |
| 16 | Thông báo bài/nội dung mới | `notifications_screen.dart` (WP AI) |
| 17 | Kiểm thử hệ thống | Chưa làm trong giai đoạn Frontend |
| 18 | Triển khai sản phẩm | Chưa làm (chỉ hướng dẫn build web/apk) |

Phân quyền giao diện: người học không thấy/không vào được trang quản trị; Người tạo nội dung chỉ thấy *Quản lý nội dung*.

## Out-of-Scope – cố ý KHÔNG đưa vào giao diện
Thương mại điện tử / giỏ hàng, thanh toán, giao hàng, livestream, video call, IoT/điều khiển thiết bị, tư vấn y tế-dinh dưỡng (không hiển thị calo/chế độ ăn y khoa),
tư vấn đầu bếp 1-1, mạng xã hội (kết bạn, chia sẻ), đa ngôn ngữ (chỉ tiếng Việt), Smart TV/thiết bị đeo, chứng chỉ,
**khóa học theo cấp độ** và **theo dõi tiến độ học tập** (chế độ nấu chỉ hiển thị bước, không lưu trạng thái hoàn thành).

## Trạng thái tích hợp
App đã nối backend (`smartcook_backend`): xác thực JWT (tự làm mới token), công thức/danh mục, yêu thích, đánh giá & bình luận,
thực đơn, thông báo, quản lý người dùng, và AI nhận diện nguyên liệu từ ảnh chụp/tải lên (`/ai/recognize`).
Chạy `--dart-define=USE_BACKEND=false` để dùng lại dữ liệu mẫu trong `lib/data/mock_data.dart`.

## Đã bổ sung ở bản này
- **39 công thức chi tiết** (`assets/data/recipes.json` và `smartcook_backend/data/recipes.json`): mỗi món có bước *Chuẩn bị nguyên liệu* kèm định lượng, các bước nêm nếm bằng muỗng canh/cà phê/gram, mức lửa, thời gian.
- **Ảnh món ăn thật**: model/UI hiển thị `imageUrl`; backend tự tìm ảnh Wikipedia/Wikimedia Commons (có ghi nguồn & giấy phép), admin tải ảnh lên hoặc bấm "Tự tìm ảnh thật".
- **Đăng nhập Google** (Web: nút Google Identity Services; Mobile: google_sign_in) → `POST /auth/google`.
- Màn hình **đặt lại mật khẩu**, **đổi mật khẩu**, **tải ảnh đại diện** từ thiết bị.
- **Video**: phát tệp .mp4/.webm trực tiếp bằng `video_player`; liên kết YouTube/ngoài mở bằng trình duyệt; báo lỗi khi liên kết hỏng. Lưu video từ trang quản trị giờ ghi xuống backend.
- **Dashboard quản trị** lấy số liệu thật từ `/admin/stats` (lượt xem 7 ngày, công thức phổ biến, theo danh mục); gửi thông báo thủ công; đổi vai trò người dùng.
- Chế độ nấu: hẹn giờ theo từng bước, danh sách nguyên liệu ở bước chuẩn bị.
- Biểu đồ đánh giá (1–5 sao) tính từ bình luận thật thay vì số cố định.

## Còn thiếu / cần tự kiểm thử trên máy bạn
- Chưa chạy thử toàn bộ trên thiết bị (môi trường soạn code không có Flutter SDK, PostgreSQL và Internet): hãy làm theo `HUONG_DAN_CHAY.md` và checklist trong `CHANGELOG_BAN_NAY.md`.
- Kiểm thử tự động mới ở mức đơn vị; chưa có kiểm thử giao diện/E2E.
- Triển khai production (hosting, HTTPS, ảnh lưu bền vững) vẫn do nhóm thực hiện theo README backend.
