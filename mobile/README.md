# Retail App (Mobile)

Ứng dụng di động (Mobile App) dành cho hệ thống bán lẻ (Retail System) được xây dựng bằng **Flutter**. Ứng dụng này tương tác với Backend API (`system-retail`).

---

## Bảng Mục Lục
1. [Môi Trường Phát Triển](#1-môi-trường-phát-triển)
   - [Yêu cầu hệ thống](#11-yêu-cầu-hệ-thống)
   - [Cài đặt & Chạy ứng dụng](#12-cài-đặt--chạy-ứng-dụng)
   - [Cấu hình API](#13-cấu-hình-api)
   - [Build APK](#14-build-apk)
2. [Hướng Dẫn Cài Đặt Ứng Dụng Trên Android](#2-hướng-dẫn-cài-đặt-ứng-dụng-trên-android)

---

## 1. Môi Trường Phát Triển

### 1.1. Yêu Cầu Hệ Thống
- **Flutter SDK**: Phiên bản `3.19.x` hoặc `3.22.x` trở lên.
- **Android Studio**: Để chạy máy ảo Android và build ứng dụng.
- **Java 17 hoặc 21**: Nếu máy đang dùng Java 25+, cần đổi Gradle JDK trong Android Studio sang **Embedded JDK (jbr-21)** tại: Settings > Build Tools > Gradle > Gradle JDK.

### 1.2. Cài Đặt & Chạy Ứng Dụng
1. Đảm bảo **Backend** (`system-retail`) đang chạy ở port **8081**.
2. Mở Terminal tại thư mục `mobile` và chạy:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

### 1.3. Cấu Hình API
Mở file `lib/core/config/api_config.dart` và sửa lại địa chỉ IP để trỏ về máy đang chạy Backend:

```dart
class ApiConfig {
  static const int port = 8081;

  static String get baseUrl {
    // Đổi IP thành IP mạng LAN của máy chạy server
    // Android Emulator dùng: 'http://10.0.2.2:$port'
    // Thiết bị thật dùng IP mạng LAN: 'http://192.168.x.x:$port'
    return 'http://192.168.2.230:$port';
  }
}
```

### 1.4. Build APK
Chạy lệnh sau để build file APK:
```bash
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
flutter build apk --debug
```
File APK sau khi build sẽ nằm tại:
```
build/app/outputs/flutter-apk/app-debug.apk
```

---

## 2. Hướng Dẫn Cài Đặt Ứng Dụng Trên Android

Người dùng cần được cung cấp file cài đặt đuôi `.apk` (file `retail_app.apk` nằm trong thư mục `release/`).

1. Tải file `.apk` về điện thoại Android (qua Zalo, Google Drive, Email,...).
2. Bấm vào file để tiến hành cài đặt.
3. Nếu điện thoại báo *"Cài đặt từ nguồn không xác định"*, hãy vào **Cài đặt (Settings)** -> Bật quyền Cho phép cài đặt ứng dụng từ nguồn này.
4. Trở ra màn hình chính, tìm và mở app **"Retail app"** để bắt đầu sử dụng.

---

*Nếu gặp khó khăn trong quá trình cài đặt hoặc kết nối, vui lòng liên hệ bộ phận Kỹ thuật.*
