# 🔥 HƯỚNG DẪN THIẾT LẬP FIREBASE

Dự án Flutter Online Shop của bạn đã được cấu hình để sử dụng Firebase Authentication và Cloud Firestore. 
Hãy thực hiện các bước dưới đây để hoàn tất thiết lập.

## 📋 YÊU CẦU

- **Node.js** đã cài đặt (để sử dụng Firebase CLI)
- **Firebase project** đã tạo trên [console.firebase.google.com](https://console.firebase.google.com)
- **Flutter SDK** đã cài đặt

---

## 🚀 BƯỚC 1: CÀI ĐẶT FLUTTERFIRE CLI

```bash
dart pub global activate flutterfire_cli
```

---

## 🔧 BƯỚC 2: CẤU HÌNH FIREBASE CHO DỰ ÁN

Chạy lệnh sau trong thư mục gốc của dự án:

```bash
flutterfire configure
```

**Lựa chọn trong quá trình cấu hình:**
- Chọn tài khoản Google của bạn
- Chọn Firebase project bạn vừa tạo
- Chọn platforms: 
  - ✅ Android
  - ✅ iOS
  - ✅ Web (nếu muốn)

Lệnh này sẽ:
- ✅ Tạo/cập nhật `lib/firebase_options.dart` 
- ✅ Cấu hình Google Services cho Android
- ✅ Cấu hình GoogleService-Info.plist cho iOS

---

## 🛠️ BƯỚC 3: CẤU HÌNH ANDROID (Nếu cần bổ sung)

**File: `android/app/build.gradle`**

```gradle
// Thêm ở dependencies (nếu chưa có)
dependencies {
    // Thêm Google Services plugin
    classpath 'com.google.gms:google-services:4.3.15'
}

// Ở cuối file android/build.gradle
allprojects {
    repositories {
        // ... existing repos
        google()
        mavenCentral()
    }
}
```

**File: `android/app/build.gradle` (module level)**

```gradle
// Thêm ở cuối file
apply plugin: 'com.google.gms.google-services'
```

---

## 📱 BƯỚC 4: CẤU HÌNH iOS

Chạy lệnh để cài đặt CocoaPods:

```bash
cd ios
pod repo update
pod install
cd ..
```

---

## 🔐 BƯỚC 5: ENABLE FIREBASE SERVICES

### Authentication (Email/Password)

1. Vào **Firebase Console** > Project của bạn
2. Chọn **Authentication** (bên trái)
3. Nhấn **Get Started**
4. Chọn **Email/Password** provider
5. Bật **Enable** và lưu

### Cloud Firestore Database

1. Vào **Firestore Database**
2. Nhấn **Create Database**
3. Chọn:
   - Region: `asia-southeast1` (hoặc gần nhất)
   - Start in **production mode** (hoặc test mode để phát triển)
4. Nhấn **Create**

### Firestore Security Rules (cho test mode)

**Cảnh báo**: Test mode là không an toàn. Chỉ dùng cho phát triển!

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Cho phép read/write nếu người dùng đã authenticate
    match /orders/{document=**} {
      allow read, write: if request.auth.uid != null;
    }
  }
}
```

---

## 📦 CÀI ĐẶT DEPENDENCIES

Chạy lệnh để lấy packages:

```bash
flutter pub get
```

---

## 📂 CẤU TRÚC FIRESTORE

### Collection: `orders`

Cấu trúc dữ liệu của mỗi đơn hàng:

```json
{
  "userId": "user123",
  "userEmail": "user@example.com",
  "items": [
    {
      "productId": 1,
      "title": "Tên sản phẩm",
      "price": 99.99,
      "quantity": 2,
      "subtotal": 199.98
    }
  ],
  "totalPrice": 199.98,
  "totalItems": 2,
  "orderDate": "2025-11-25T10:30:00Z",
  "status": "pending"
}
```

---

## ✅ KIỂM TRA THIẾT LẬP

Chạy ứng dụng:

```bash
flutter run
```

### Test flow:

1. **Đăng ký** - Tạo tài khoản mới
   - Email: `test@example.com`
   - Mật khẩu: `123456`

2. **Xem sản phẩm** - Danh sách từ Fake Store API sẽ tải

3. **Thêm vào giỏ hàng** - Thêm vài sản phẩm

4. **Thanh toán** - Nhấn "Thanh toán" 
   - Đơn hàng sẽ được lưu vào Firestore
   - Order ID sẽ hiển thị
   - Giỏ hàng sẽ được xóa

5. **Kiểm tra Firestore**:
   - Mở Firebase Console
   - Vào Firestore Database
   - Xem collection `orders`
   - Bạn sẽ thấy đơn hàng mới được tạo

---

## 🐛 TROUBLESHOOTING

### Lỗi: "firebase_core not configured"

**Giải pháp**: Chạy lại `flutterfire configure`

```bash
flutterfire configure --overwrite
```

### Lỗi: "Permission denied" khi lưu đơn hàng

**Giải pháp**: Kiểm tra Firestore Security Rules

### Lỗi: "The specified CustomKey config is invalid"

**Giải pháp**: Xóa đi và tạo lại `firebase_options.dart`

```bash
rm lib/firebase_options.dart
flutterfire configure
```

### iOS build fails

**Giải pháp**:

```bash
cd ios
rm -rf Pods Podfile.lock
pod repo update
pod install
cd ..
flutter clean
flutter pub get
```

---

## 📚 TÀI LIỆU THAM KHẢO

- [Firebase Flutter Docs](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Firebase Auth Documentation](https://firebase.google.com/docs/auth)

---

## 💡 MẸO

- Kiểm tra **Firestore Rules** nếu gặp lỗi permission
- Dùng **Test mode** để phát triển (nhưng nhớ chuyển sang Production trước khi deploy)
- Giữ **firebase_options.dart** an toàn, không commit lên public repo
- Dùng **Firebase Emulator** cho testing offline

---

**Chúc mừng! Ứng dụng của bạn đã sẵn sàng với Firebase! 🎉**
