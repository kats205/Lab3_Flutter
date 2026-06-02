# Giao diện Tìm kiếm Việc làm - Lab 3 Flutter

Ứng dụng Flutter hiển thị và quản lý hồ sơ cá nhân của người tìm việc. Dự án sử dụng cơ sở dữ liệu SQLite để lưu trữ và đồng bộ thông tin hồ sơ của người dùng.

## Các tính năng chính

- Hồ sơ cá nhân: Hiển thị ảnh đại diện, thông tin liên hệ, số lượng người theo dõi.
- Thông tin chi tiết: Giới thiệu bản thân, kinh nghiệm làm việc, học vấn, kỹ năng, ngôn ngữ, giải thưởng và hồ sơ đính kèm (Resume).
- Lưu trữ cục bộ: Tự động khởi tạo và đồng bộ dữ liệu vào cơ sở dữ liệu SQLite.

## Thư viện sử dụng

- Flutter SDK
- sqflite
- path
- Cupertino Icons

## Cấu trúc thư mục

Thư mục lib gồm có:
- database_helper.dart: Quản lý cơ sở dữ liệu SQLite.
- edit_profile_screen.dart: Giao diện chỉnh sửa hồ sơ.
- main.dart: Giao diện hiển thị hồ sơ và khởi chạy ứng dụng.

## Hướng dẫn chạy ứng dụng

1. Tải các thư viện cần thiết:
   flutter pub get

2. Chạy ứng dụng:
   flutter run

## Cấu trúc bảng cơ sở dữ liệu

Bảng profile gồm các trường sau:
- id: Khóa chính.
- about_me: Giới thiệu bản thân.
- has_resume: Trạng thái CV (0 hoặc 1).
- experiences: Danh sách kinh nghiệm (chuỗi JSON).
- educations: Danh sách học vấn (chuỗi JSON).
- skills: Danh sách kỹ năng (chuỗi JSON).
- languages: Danh sách ngôn ngữ (chuỗi JSON).
- appreciations: Danh sách giải thưởng (chuỗi JSON).
