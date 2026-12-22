# Bài tập 1 – Thực hành kết nối REST API với Flutter

- **Sinh viên:** Lê Lương Đại Hợp
- **MSSV:** 2380600761
- **Môn:** Lập trình Thiết bị Di động (Flutter) – HUTECH
- **API:** `https://buiphukhuyen.io.vn/api` (xác thực bằng Bearer Token, dùng `package:http`)

## Chức năng

| Bước Lab | API | Màn hình |
| --- | --- | --- |
| 1. Auth Login/Reg | `POST /api/auth/login`, `POST /api/auth/register` | Đăng nhập / Kích hoạt tài khoản |
| 2. GET List | `GET /api/post` | Màn hình 1 – Danh sách |
| 3. GET Detail | `GET /api/post/{id}` | Màn hình 3 – Chi tiết |
| 4. POST Create | `POST /api/post` | Màn hình 2 – Thêm mới |
| 5. PUT Update | `PUT /api/post/{id}` | Màn hình 4 – Cập nhật |
| 6. DELETE Post | `DELETE /api/post/{id}` | Nút **Xóa** ở màn hình Chi tiết |

Ngoài ra:

- Token được lưu bằng `shared_preferences`, mở lại app không phải đăng nhập lại.
- Mọi request CRUD gửi header `Authorization: Bearer <token>`.
- Báo lỗi theo mã HTTP: 400, 401 (tự quay về màn hình đăng nhập), 403, 404, 429.
- Kéo xuống để tải lại danh sách / chi tiết.

## Cấu trúc mã nguồn

```text
lib/
├── main.dart                    # Khởi động app, kiểm tra token đã lưu
├── models/post.dart             # Model Post {id, title, body} và Student
├── services/api_service.dart    # Gọi REST API bằng package:http
└── screens/
    ├── login_screen.dart        # Đăng nhập + Kích hoạt tài khoản
    ├── post_list_screen.dart    # Màn hình 1: Danh sách
    ├── post_form_screen.dart    # Màn hình 2 & 4: Thêm mới / Cập nhật
    ├── post_detail_screen.dart  # Màn hình 3: Chi tiết (Sửa, Xóa)
    └── error_handler.dart       # Hiển thị lỗi, xử lý hết hạn token
```

## Cách chạy

```bash
flutter pub get
flutter run          # chạy trên máy ảo Android hoặc điện thoại
flutter test         # chạy unit/widget test
```
