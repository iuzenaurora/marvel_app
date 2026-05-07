# Marvel Travel - Ứng dụng Du lịch Việt Nam

## Mô tả
Ứng dụng Flutter được thiết kế theo Figma design cho ứng dụng giới thiệu địa điểm du lịch Việt Nam - **Marvel Travel**.

## Cấu trúc thư mục

```
marvel_travel/
├── lib/
│   ├── main.dart                    # Entry point
│   ├── theme/
│   │   └── app_theme.dart           # Màu sắc, typography, constants
│   ├── screens/
│   │   └── home_screen.dart         # Màn hình chính (Hero + Scroll content)
│   └── widgets/
│       ├── app_bar_widget.dart      # AppBar với logo Marvel + theme toggle
│       ├── bottom_nav_bar.dart      # Bottom navigation (Home/Map/Search/Bookmark/Profile)
│       ├── drawer_widget.dart       # Drawer menu (đăng nhập / đã đăng nhập)
│       ├── blog_card.dart           # Card bài viết blog du lịch
│       ├── destination_card.dart    # Card điểm đến hấp dẫn
│       └── section_header.dart     # Header section với nút "Tất cả"
├── assets/
│   ├── images/                      # ← Thêm ảnh vào đây
│   │   ├── app_logo.png
│   │   ├── hero_bg.jpg
│   │   ├── hoan_kiem.jpg
│   │   ├── lang_biang.jpg
│   │   ├── ha_long.jpg
│   │   ├── hoi_an.jpg
│   │   └── cat_tien.jpg
│   └── fonts/                       # ← Thêm font Be Vietnam Pro vào đây
│       ├── BeVietnamPro-Thin.ttf
│       ├── BeVietnamPro-ExtraLight.ttf
│       ├── BeVietnamPro-Light.ttf
│       ├── BeVietnamPro-Regular.ttf
│       ├── BeVietnamPro-Medium.ttf
│       ├── BeVietnamPro-SemiBold.ttf
│       ├── BeVietnamPro-Bold.ttf
│       ├── BeVietnamPro-ExtraBold.ttf
│       └── BeVietnamPro-Black.ttf
└── pubspec.yaml
```

## Cài đặt & Chạy

### 1. Tải font Be Vietnam Pro
- Truy cập: https://fonts.google.com/specimen/Be+Vietnam+Pro
- Tải về và đặt vào `assets/fonts/`

### 2. Thêm hình ảnh
- Đặt ảnh vào thư mục `assets/images/`
- Đặt tên file theo cấu trúc trong pubspec.yaml

### 3. Chạy ứng dụng
```bash
flutter pub get
flutter run
```

## Design System

### Màu sắc chính
| Tên | Hex |
|-----|-----|
| Primary Green | `#00AE2C` |
| Primary Light | `#32D445` |
| Dark Blue | `#1F04B3` |
| Dark Green | `#004311` |

### Typography
- Font: **Be Vietnam Pro** (Google Fonts)
- Trọng số: 100–900

### Màn hình đã thiết kế
1. ✅ **HomeScreen_Onboarding** - Hero fullscreen với ảnh nền Cầu Vàng Đà Nẵng
2. ✅ **Home (Lướt xuống) 1** - Blog du lịch + Điểm đến hấp dẫn
3. ✅ **AppBar** - Logo, tên app gradient, theme toggle, menu
4. ✅ **BottomNavBar** - Home, Map, Search, Bookmark, Profile
5. ✅ **Drawer** - Menu đầy đủ, trạng thái đăng nhập/chưa đăng nhập

## Ghi chú
- Tất cả placeholder hiện đang dùng icon/gradient thay vì ảnh thật
- Khi thêm assets, app sẽ tự động hiển thị đúng ảnh
- Dark mode có thể mở rộng qua `ThemeMode` trong `main.dart`
