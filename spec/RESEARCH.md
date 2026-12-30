# Nghiên cứu 6 dự án (31/12/2026)
| Dự án | Licence | Cơ chế | Điểm mạnh | Điểm yếu |
|---|---|---|---|---|
| Lara-f2 (Ping-2o, 389e7ee) | AGPL-3.0 | Terminus kernel + RemoteCall SpringBoard | **Snow rơi thật**, IconBounce, TweakLoader preview, font, passcode, NiceBar, dirtyZero, bubble mode | Beta, respring, mất khi reboot, nhiều mục nguy hiểm |
| Cyanide (kolbicz, e057944) | AGPL-3.0 | DarkSword/Terminus, RemoteCall | Gói tweak phong phú, NiceBar/SnowBoard gốc | Không Snow rơi; bản iPad khác lõi iOS27 |
| Penumbra (TararaDotJoshua, dbf6035) | AGPL-3.0 | Terminus + Cyanide-terminus 2.0.9 | Lõi mới, Hide Dock Background + iPad Dock chạy iOS27, keep-alive rõ ràng | Beta, không Snow rơi, phải giữ app nền |
| Erosion (jailbreakdotparty, 650b04b) | GPL-3.0 | worse_query/blobswap sandbox escape | Ghi cấu hình bền qua reboot, nhẹ | Không chèn SpringBoard, không Snow/font live |
| GestaltMoon (eliyaabouei, e1ff431) | GPL-3.0 | Terminus fallback hotd0g/Splork | Wallpaper/passcode/dialer, diagnostics, backup | Không Snow, fallback mất Font Overwrite |
| Samae (Mikasa-san, 93e3dcc) | GPL-3.0 | Như GestaltMoon + Terminus | UX/search/status bar tốt | Không Snow |
## Quyết định
Lõi = Lara-f2 (duy nhất đáp ứng Snow bắt buộc). Lấy: preset bền kiểu Erosion (lưu cấu hình, áp lại 1 chạm sau reboot), cảnh báo keep-alive + một live tweak/lần kiểu Penumbra, diagnostics/backup kiểu GestaltMoon/Samae, giấu mục nguy hiểm/broken, Việt hoá, identity riêng. Không trộn lõi kernel của Penumbra vào Lara (rủi ro vỡ, không test được trên Linux).

## Bổ sung 31/12/2026: GestaltX và Eagle

### GestaltX (huami1314/GestaltX, GPL-3.0)
- MobileGestalt hidden features: chỉ đưa mục an toàn, có sao lưu gốc và khôi phục một chạm trước khi áp dụng.
- iPhone 13 Pro Max: không bật Apple Intelligence/Siri AI/AOD thật (thiếu phần cứng); thử một mục mỗi lần, sao lưu bằng máy tính trước.
- iPad Air M2 iPadOS 18.5: Apple Intelligence bật chính thức trong Cài đặt, không cần GestaltX.
- Ý tưởng đưa vào Tien Snow: preset an toàn + backup/restore rõ ràng, mục nguy hiểm giữ ẩn khỏi UI.

### Eagle (Aura Studio)
- Eagle hỗ trợ tới iOS 26.0.1, không chạy iPhone iOS 27.0; không đưa lõi vào để tránh vỡ.
- Ý tưởng Aura phát sáng quanh Dock/Dynamic Island ghi nhận để làm sau nếu cơ chế RemoteCall cho phép và test được.
- iPad iPadOS 18.5 cài Eagle riêng được.

## Tên nội bộ còn lại (sau audit GPT)
- Thư mục/target/executable `lara`, scheme cũ `lara`/`cyanide` giữ để tương thích; scheme mới `tiensnow` đứng đầu, CFBundleURLName đã đổi sang `com.tiendz2k.tiensnow.actions`.
- Đổi tên target/executable cần sửa project lớn, rủi ro vỡ build chưa kiểm chứng trên macOS nên chưa làm.
