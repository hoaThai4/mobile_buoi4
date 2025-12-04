# School Management App

Ứng dụng Flutter quản lý trường học với Firebase.

## Tính năng

- Đăng nhập/Đăng ký với vai trò: Học sinh, Phụ huynh, Giáo viên
- Xem lịch học
- Xem điểm số với biểu đồ
- Nhận thông báo
- Upload avatar với Cloudinary
- Giáo viên có thể thêm điểm và gửi thông báo

## Cài đặt

1. Clone repo
2. Chạy `flutter pub get`
3. Cấu hình Firebase: Thêm google-services.json vào android/app
4. Cấu hình Cloudinary trong cloudinary_service.dart
5. Chạy `flutter run`

## Firestore Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Cấu trúc dữ liệu

- users: {email, name, avatar, role, studentCode (for student), linkedStudentCode (for parent)}
- students: {name, class, studentCode, createdAt}
- schedules: {studentId, subject, date, time, room}
- grades: {studentCode, subject, score, note, createdAt}
- notifications: {title, message, targetUserId, createdAt}
