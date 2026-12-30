# Spec — Tien Snow 1.0.0 (cho Tiến)
## Problem
Tiến phải dùng nhiều app rời rạc; Snow chỉ có ở Lara, cấu hình mất khi reboot, nhiều mục nguy hiểm/broken, UI tiếng Anh, branding upstream.
## Solution
Một app cá nhân hoá trên lõi Lara-f2: Snow, font Sriracha VN/EN, IconBounce, NiceBar pin %, passcode theme, SnowBoard Lite, Hide Home Bar, Dock 5 icon/scale, thử Clear Passcode Background, AssistiveTouch bubble. UI tiếng Việt, chào Tiến, icon sóng/sao băng không chữ T, nhẹ.
## User Stories
1. Là Tiến, tôi bật Snow 1 chạm để màn hình chính có tuyết rơi.
2. Là Tiến, tôi áp lại toàn bộ preset sau reboot bằng 1 nút.
3. Là Tiến, tôi đổi font Sriracha đủ dấu tiếng Việt.
4. Là Tiến, tôi thấy % pin đẹp trên thanh trạng thái.
5. Là Tiến, tôi đổi theme icon/passcode đồng bộ.
6. Là Tiến, tôi không thấy mục nguy hiểm/broken gây respring.
## Implementation Decisions
Fork Lara-f2 AGPL-3.0, giữ NOTICE/licence, đổi tên/bundle/icon, Việt hoá chuỗi chính, giấu App Decrypt/Unblacklist/Flag Flipper/VarClean/Screen Time/DarkBoard/MobileGestalt khỏi UI (code giữ nguyên để không vỡ build), thêm trang Preset của Tiến + hướng dẫn áp lại sau reboot, đóng gói font Sriracha + theme/passcode mẫu trong repo.
## Testing Decisions
Test tĩnh nhiều vòng trên Linux: cấu trúc project, plist hợp lệ, chuỗi Việt, không branding upstream ở UI chính, icon đúng kích thước, font đủ glyph VN, zip theme/passcode đúng chuẩn, grep mục nguy hiểm đã giấu. Không có Xcode/iPhone nên không compile/device-test được — nói rõ.
## Out of Scope
Jailbreak thật, AOD phần cứng, ẩn Dock nền iOS27 (chưa chứng minh), phát hành công khai.
