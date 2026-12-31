# NOTICE — Aurora 1.0.0 (bản cá nhân cho Tiến, không phát hành)
Dựa trên Lara-f2 (Ping-2o/lara-f2, AGPL-3.0, commit 389e7ee), gồm các port Cyanide (kolbicz/Cyanide, AGPL-3.0). Ý tưởng preset bền học từ Erosion (GPL-3.0), keep-alive từ Penumbra (AGPL-3.0), diagnostics/backup từ GestaltMoon/Samae (GPL-3.0) — không sao chép mã của bốn dự án sau. Font Sriracha: SIL OFL (Google Fonts). Toàn bộ mã nguồn kèm theo theo AGPL-3.0, xem LICENSE.

Bổ sung trang trí màn hình chính (ẩn chấm trang, ngày cạnh đồng hồ, ẩn nhãn icon, dock trong suốt): ý tưởng cơ chế tham khảo jinsb của 34306 (Huy Nguyen, github.com/34306/jinsb, không khai báo giấy phép) — chỉ học cơ chế, toàn bộ mã là tự viết gốc trên RemoteCall của Lara, không sao chép mã jinsb.

Ẩn nền Dock: ý tưởng cơ chế tham khảo phần SpringBoard materials của Cyanide (terminus) và Penumbra (nền Dock là MTMaterialView qua rootFolderView.dockView.backgroundView) — chỉ học cơ chế, mã Aurora tự viết gốc (chỉ bật/tắt ẩn lớp material qua RemoteCall), không sao chép mã Cyanide/Penumbra.

- Hide Dock Background mechanism learned from kolbicz/Cyanide-terminus (AGPL-3.0): glass-view swap plus neutralising glass re-apply methods. Aurora implementation is original code.
