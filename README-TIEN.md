# Tien Snow 1.0.0 — của Tiến
Snow rơi, IconBounce, font Sriracha, NiceBar pin %, passcode/theme, Dock 5 icon, Hide Home Bar, bubble AssistiveTouch.
## Build (cần Mac + Xcode — VM Linux không compile iOS được)
1. Mở `lara.xcodeproj` bằng Xcode, chọn scheme `lara`.
2. Hoặc chạy `./ipabuild.sh` trên Mac để ra IPA chưa ký.
3. Ký/cài bằng BariStore/SideStore bằng Apple ID phụ của cậu.
## Dùng
Mở app → Initialize System → Initialize RemoteCall → tab Của Tiến → Snow & Hiệu ứng → bật Snow + IconBounce → Apply. Sau reboot áp lại (giới hạn cơ chế, như Lara).
## Preset gợi ý
Snow tuyết nhẹ rơi chậm trắng; Dock 5 icon scale 80%; NiceBar Bottom Center = Battery; font trong TienAssets.

## Cập nhật sau audit GPT 31/12/2026
- ipabuild.sh: chỉ gỡ chữ ký khi có `_CodeSignature`.
- Thêm ngôn ngữ `vi` (CFBundleLocalizations, knownRegions, `lara/vi.lproj`), dịch tiêu đề chính gồm "Ẩn thanh Home"; chuỗi sâu chưa dịch hết.
- `spec/` đã nằm trong gói mã nguồn.
- Scheme `tiensnow` mới; tên nội bộ `lara`/`cyanide` còn giữ để tương thích, xem spec/RESEARCH.md.
- Chưa có IPA, chưa test máy thật; cần GitHub Actions macOS hoặc Mac thật.
