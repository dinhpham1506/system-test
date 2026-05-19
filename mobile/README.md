# Mobile — Flutter

App gọi API backend (`system-retail`).

## Chạy

Backend phải chạy trước (port **8081**). Xem [../system-retail/README.md](../system-retail/README.md).

```bash
cd mobile
flutter pub get
flutter run
```

## Base URL API

| Máy | URL |
|-----|-----|
| Android emulator | `http://10.0.2.2:8081` |
| iOS simulator | `http://localhost:8081` |
| Device thật | IP máy dev, vd `http://192.168.1.x:8081` |

Sẽ gom vào config trong `lib/` khi code màn hình.

## Màn cần làm (bài test)

1. Admin — CRUD sản phẩm  
2. User — danh sách SP, đặt hàng  
3. Admin — xem đơn  

Hiện mới scaffold project, chưa nối API.
