import SwiftUI

/// Trang trí màn hình chính — mã gốc của Aurora trên RemoteCall.
/// Ý tưởng cơ chế tham khảo jinsb (34306), không sao chép mã.
/// Hiệu ứng áp một lần: mất khi SpringBoard khởi động lại (respring/reboot).
struct AuroraHomeDecorView: View {
    @ObservedObject var mgr: laramgr
    @State private var running = false
    @State private var lastResult = ""

    var body: some View {
        List {
            if !mgr.rcready {
                Section {
                    Label("RemoteCall chưa sẵn sàng. Hãy Chạy exploit rồi Khởi tạo RemoteCall ở Trang chủ trước, các nút dưới sẽ sáng lên.",
                          systemImage: "lock.fill")
                        .font(.subheadline)
                }
            }
            Section {
                Button("Ngày cạnh đồng hồ (HH:mm dd/MM)") {
                    run("Ngày cạnh đồng hồ") {
                        status_bar_time_format(mgr.sbProc, "HH:mm dd/MM")
                        return "Đã đặt định dạng HH:mm dd/MM"
                    }
                }
                Button("Ngày dưới đồng hồ (thử nghiệm)") {
                    run("Ngày dưới đồng hồ") {
                        status_bar_time_format(mgr.sbProc, "HH:mm\nEEE dd/MM")
                        return "Đã thử định dạng hai dòng; nếu bị cắt, chọn lại HH:mm"
                    }
                }
                Button("Khôi phục đồng hồ HH:mm") {
                    run("Khôi phục đồng hồ") {
                        status_bar_time_format(mgr.sbProc, "HH:mm")
                        return "Đã khôi phục HH:mm"
                    }
                }
            } header: {
                Text("Đồng hồ thanh trạng thái")
            } footer: {
                Text("Cập nhật mỗi phút. Định dạng hai dòng có thể bị thanh trạng thái cắt ngắn tuỳ máy.")
            }

            Section {
                Button("Ẩn chấm trang") {
                    run("Ẩn chấm trang") {
                        describe(aurora_set_page_dots_hidden(mgr.sbProc, 1), action: "ẩn chấm trang")
                    }
                }
                Button("Hiện lại chấm trang") {
                    run("Hiện chấm trang") {
                        describe(aurora_set_page_dots_hidden(mgr.sbProc, 0), action: "hiện chấm trang")
                    }
                }
            } header: {
                Text("Chấm trang màn hình chính")
            } footer: {
                Text("Áp một lần qua RemoteCall; chấm trang có thể hiện lại khi SpringBoard tạo lại giao diện hoặc sau respring.")
            }

            Section {
                Button("Ẩn tên dưới icon", role: .destructive) {
                    run("Ẩn tên icon") {
                        let n = hide_icon_labels(mgr.sbProc)
                        return n > 0 ? "Đã ẩn tên của \(n) icon" : "Ẩn tên icon thất bại (\(n))"
                    }
                }
            } header: {
                Text("Tên dưới icon")
            } footer: {
                Text("Mờ dần theo phần trăm không làm được qua RemoteCall (không truyền được số thực), nên Aurora chỉ ẩn hẳn. Muốn hiện lại tên phải respring hoặc khởi động lại máy.")
            }

            Section {
                Button("Dock trong suốt (bỏ kính)") {
                    run("Dock trong suốt") {
                        describe(aurora_clear_dock_glass(mgr.sbProc, 1), action: "bỏ kính dock")
                    }
                }
                Button("Khôi phục kính dock") {
                    run("Khôi phục kính dock") {
                        describe(aurora_clear_dock_glass(mgr.sbProc, 0), action: "khôi phục kính dock")
                    }
                }
                Button("Ẩn nền Dock") {
                    run("Ẩn nền Dock") {
                        describe(aurora_set_dock_background_hidden(mgr.sbProc, 1), action: "ẩn nền Dock")
                    }
                }
                Button("Khôi phục nền Dock") {
                    run("Khôi phục nền Dock") {
                        describe(aurora_set_dock_background_hidden(mgr.sbProc, 0), action: "khôi phục nền Dock")
                    }
                }
            } header: {
                Text("Dock")
            } footer: {
                Text("Ẩn nền Dock: bỏ hẳn lớp kính phía sau Dock theo cơ chế Cyanide terminus, icon Dock vẫn giữ nguyên, giữ được qua đổi sáng/tối và sắp xếp lại Dock cho tới khi bấm Khôi phục nền Dock, respring hoặc khởi động lại máy. Dock trong suốt (bỏ kính) chỉ máy có dock nổi (iPad, iPhone Duo) mới có lớp kính này.")
            }

            Section {
                Text("Đã có sẵn trong Aurora: tốc độ mạng (Pin %, theme icon, trạng thái), Dock 5 icon và lưới màn hình chính (RemoteCall Customizer), hiệu ứng chuyển trang Cylinder (Công cụ thêm). Cửa sổ nổi kiểu MilkyWay và bố cục Atria đầy đủ cần hook thường trú trong SpringBoard nên không làm qua RemoteCall một lần được.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Ghi chú")
            }

            if !lastResult.isEmpty {
                Section("Kết quả") {
                    Text(lastResult).font(.subheadline)
                }
            }
        }
        .auroraListStyle()
        .navigationTitle("Trang trí màn hình chính")
        .navigationBarTitleDisplayMode(.inline)
        .disabled(running || !mgr.rcready)
    }

    private func describe(_ code: Int32, action: String) -> String {
        switch code {
        case -2: return "Máy này không hỗ trợ \(action) (không thấy thành phần giao diện tương ứng)"
        case -1: return "RemoteCall chưa sẵn sàng, chưa \(action) được"
        case 0: return "Không tìm thấy thành phần nào để \(action)"
        default: return "Đã \(action) (\(code) thành phần)"
        }
    }

    private func run(_ name: String, _ work: @escaping () -> String) {
        guard mgr.rcready, !running else { return }
        running = true
        mgr.logmsg("(aurora) \(name)...")
        DispatchQueue.global(qos: .userInitiated).async {
            let result = work()
            DispatchQueue.main.async {
                running = false
                lastResult = result
                mgr.logmsg("(aurora) \(result)")
            }
        }
    }
}
