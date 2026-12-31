import SwiftUI
import UniformTypeIdentifiers

// MARK: - Aurora theme (lớp giao diện, không chạm lõi C/ObjC)

enum AuroraTheme {
    static let background = Color(red: 0.05, green: 0.06, blue: 0.09)
    static let card = Color(red: 0.10, green: 0.12, blue: 0.17)
    static let wave = LinearGradient(
        colors: [Color(red: 0.20, green: 0.85, blue: 0.95),
                 Color(red: 0.35, green: 0.45, blue: 1.00),
                 Color(red: 0.75, green: 0.35, blue: 0.95)],
        startPoint: .leading, endPoint: .trailing)
    static let accent = Color(red: 0.35, green: 0.75, blue: 1.00)
}

struct AuroraBackground: View {
    var body: some View {
        ZStack {
            AuroraTheme.background.ignoresSafeArea()
            VStack {
                AuroraTheme.wave
                    .frame(height: 180)
                    .opacity(0.35)
                    .blur(radius: 60)
                    .ignoresSafeArea(edges: .top)
                Spacer()
            }
        }
    }
}

extension View {
    /// Nền tối trung tính + thẻ bo góc cho các màn hình dạng List.
    func auroraListStyle() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(AuroraBackground())
            .tint(AuroraTheme.accent)
    }
}

struct AuroraStatusPill: View {
    let title: String
    let ok: Bool
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: ok ? "checkmark.circle.fill" : "circle.dashed")
                .foregroundStyle(ok ? .green : .secondary)
            Text(title).font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(AuroraTheme.card, in: Capsule())
        .overlay(Capsule().strokeBorder(AuroraTheme.accent.opacity(0.35), lineWidth: 1))
    }
}

// MARK: - 1) Chế độ an toàn

/// Mặc định bật: mục rủi ro bị khoá. Muốn hiện phải gạt công tắc riêng kèm cảnh báo.
enum AuroraSafeMode {
    static let safeKey = "auroraSafeMode"
    static let showRiskyKey = "auroraShowRisky"
    static var isOn: Bool {
        UserDefaults.standard.object(forKey: safeKey) as? Bool ?? true
    }
    static var riskyVisible: Bool {
        !isOn || UserDefaults.standard.bool(forKey: showRiskyKey)
    }
}

struct AuroraSafeModeSection: View {
    @AppStorage(AuroraSafeMode.safeKey) private var safeMode = true
    @AppStorage(AuroraSafeMode.showRiskyKey) private var showRisky = false
    @State private var confirmShowRisky = false

    var body: some View {
        Section(header: HeaderLabel(text: "Chế độ an toàn", icon: "shield.lefthalf.filled")) {
            Toggle("Chế độ an toàn", isOn: $safeMode)
            if safeMode {
                Toggle("Hiện mục rủi ro", isOn: Binding(
                    get: { showRisky },
                    set: { newValue in
                        if newValue { confirmShowRisky = true } else { showRisky = false }
                    }))
                Text("Đang bật chế độ an toàn: các mục rủi ro bị khoá. Chỉ mở khi cậu thật sự cần, và mở từng mục một.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .alert("⚠️ Hiện mục rủi ro?", isPresented: $confirmShowRisky) {
            Button("Huỷ", role: .cancel) { }
            Button("Hiện mục rủi ro", role: .destructive) { showRisky = true }
        } message: {
            Text("Các mục rủi ro có thể làm máy treo, respring liên tục hoặc phải khởi động lại để khôi phục. Snow và font sẽ mất sau khi khởi động lại. Cậu vẫn muốn hiện chứ?")
        }
    }
}

// MARK: - 2) Sao lưu / khôi phục cấu hình

enum AuroraBackup {
    static let keys = ["auroraSafeMode", "auroraShowRisky", "auroraSnowFlakes",
                       "auroraSnowSpeed", "selectedMethod", "keepAlive",
                       "showFMInTabs", "logsdisplaymode", "appLanguage"]
    static func exportData() -> Data {
        var dict: [String: Any] = ["auroraBackupVersion": 1]
        for key in keys {
            if let value = UserDefaults.standard.object(forKey: key) {
                dict[key] = value
            }
        }
        return (try? JSONSerialization.data(withJSONObject: dict,
                                            options: [.prettyPrinted, .sortedKeys])) ?? Data()
    }
    static func importData(_ data: Data) -> Bool {
        guard let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              dict["auroraBackupVersion"] != nil else { return false }
        for key in keys {
            if let value = dict[key] {
                UserDefaults.standard.set(value, forKey: key)
            }
        }
        return true
    }
}

struct AuroraBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data = Data()) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct AuroraBackupView: View {
    @State private var exporting = false
    @State private var importing = false
    @State private var message: String?

    var body: some View {
        List {
            Section {
                Button {
                    exporting = true
                } label: {
                    Label("Xuất sao lưu cấu hình", systemImage: "square.and.arrow.up")
                }
                Button {
                    importing = true
                } label: {
                    Label("Nhập sao lưu cấu hình", systemImage: "square.and.arrow.down")
                }
            } footer: {
                Text("Sao lưu gồm chế độ an toàn, độ dày/tốc độ tuyết và các lựa chọn trong app. Khôi phục xong nên mở lại app để áp dụng đầy đủ.")
            }
            if let message {
                Section { Text(message).font(.footnote) }
            }
        }
        .auroraListStyle()
        .navigationTitle("Sao lưu cấu hình")
        .fileExporter(isPresented: $exporting,
                      document: AuroraBackupDocument(data: AuroraBackup.exportData()),
                      contentType: .json,
                      defaultFilename: "Aurora-cau-hinh.json") { result in
            switch result {
            case .success: message = "Đã xuất sao lưu cấu hình."
            case .failure(let error): message = "Xuất sao lưu thất bại: \(error.localizedDescription)"
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url):
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                if let data = try? Data(contentsOf: url), AuroraBackup.importData(data) {
                    message = "Đã khôi phục cấu hình. Hãy mở lại app để áp dụng đầy đủ."
                } else {
                    message = "File không phải sao lưu cấu hình của Aurora."
                }
            case .failure(let error):
                message = "Nhập sao lưu thất bại: \(error.localizedDescription)"
            }
        }
    }
}

// MARK: - 3) Chỉnh độ dày + tốc độ tuyết kèm xem trước

struct AuroraSnowSettingsView: View {
    @AppStorage("auroraSnowFlakes") private var flakes = 85.0
    @AppStorage("auroraSnowSpeed") private var speed = 1.0

    var body: some View {
        List {
            Section(header: HeaderLabel(text: "Xem trước", icon: "eye")) {
                AuroraSnowPreview(flakes: Int(flakes), speed: speed)
                    .frame(height: 220)
                    .listRowInsets(EdgeInsets())
            }
            Section(header: HeaderLabel(text: "Tuyết rơi", icon: "snowflake")) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Độ dày tuyết")
                        Spacer()
                        Text("\(Int(flakes)) bông").foregroundStyle(.secondary)
                    }
                    Slider(value: $flakes, in: 10...200, step: 5)
                }
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Tốc độ rơi")
                        Spacer()
                        Text(String(format: "%.1f×", speed)).foregroundStyle(.secondary)
                    }
                    Slider(value: $speed, in: 0.2...3.0, step: 0.1)
                }
            }
            Section {
                Text("Giá trị được lưu làm cấu hình của cậu (kèm trong sao lưu). Khi áp Snow ở màn “Snow & Hiệu ứng”, chỉnh hai thanh trượt Flakes và Fall speed cùng giá trị này.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .auroraListStyle()
        .navigationTitle("Chỉnh tuyết")
    }
}

struct AuroraSnowPreview: View {
    let flakes: Int
    let speed: Double

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                context.fill(Path(CGRect(origin: .zero, size: size)),
                             with: .color(AuroraTheme.background))
                for i in 0..<max(flakes, 0) {
                    // Vị trí giả ngẫu nhiên ổn định theo chỉ số bông tuyết.
                    let seedX = Double((i * 2654435761) % 1000) / 1000.0
                    let seedY = Double((i * 40503) % 1000) / 1000.0
                    let fall = (seedY + t * 0.05 * speed * (0.6 + seedX * 0.7))
                        .truncatingRemainder(dividingBy: 1.0)
                    let sway = sin(t * (0.8 + seedX) + Double(i)) * 8
                    let x = seedX * size.width + sway
                    let y = fall * size.height
                    let r = 1.2 + seedX * 2.4
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                                 with: .color(.white.opacity(0.55 + seedX * 0.45)))
                }
            }
        }
    }
}

// MARK: - 4) Nhắc áp dụng lại sau reboot

enum AuroraRebootReminder {
    private static let key = "auroraLastBootTime"
    /// Trả về true nếu máy vừa khởi động lại kể từ lần mở app trước.
    static func checkAndRecord() -> Bool {
        let boot = Date().timeIntervalSince1970 - ProcessInfo.processInfo.systemUptime
        let stored = UserDefaults.standard.double(forKey: key)
        UserDefaults.standard.set(boot, forKey: key)
        guard stored > 0 else { return false }
        return abs(boot - stored) > 120
    }
}

// MARK: - 5) Trang chẩn đoán

struct AuroraDiagnosticsView: View {
    @EnvironmentObject private var mgr: laramgr
    @AppStorage(AuroraSafeMode.safeKey) private var safeMode = true
    @AppStorage("auroraSnowFlakes") private var flakes = 85.0
    @AppStorage("auroraSnowSpeed") private var speed = 1.0

    private func row(_ title: String, _ ok: Bool, _ detail: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle")
                .foregroundStyle(ok ? .green : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    var body: some View {
        List {
            Section(header: HeaderLabel(text: "Hệ thống", icon: "stethoscope")) {
                row("Kernel (Run Exploit)", mgr.dsready,
                    mgr.dsready ? "Đã sẵn sàng" : "Chưa chạy hoặc chưa thành công")
                row("Offsets", mgr.hasOffsets,
                    mgr.hasOffsets ? "Đã có kernelcache offsets" : "Chưa có offsets")
                row("Hồ sơ thiết bị", mgr.profileReady,
                    mgr.profileReady ? "Có hồ sơ ký cho máy này" : "Chưa có hồ sơ ký phù hợp")
                row("VFS", mgr.vfsready, mgr.vfsready ? "Đã khởi tạo" : "Chưa khởi tạo")
                row("Thoát sandbox", mgr.sbxready, mgr.sbxready ? "Đã sẵn sàng" : "Chưa sẵn sàng")
                row("RemoteCall", mgr.rcready,
                    mgr.rcready ? "Đang kết nối SpringBoard" : "Chưa kết nối SpringBoard")
            }
            Section(header: HeaderLabel(text: "Cấu hình của cậu", icon: "person.crop.circle")) {
                row("Chế độ an toàn", safeMode,
                    safeMode ? "Đang bật, mục rủi ro bị khoá" : "Đang tắt")
                row("Tuyết", true,
                    "Độ dày \(Int(flakes)) bông, tốc độ \(String(format: "%.1f", speed))×")
                row("Font Sriracha", mgr.vfsready,
                    mgr.vfsready ? "Có thể áp font qua Font Overwrite" : "Cần khởi tạo hệ thống trước")
            }
            Section(header: HeaderLabel(text: "Thiết bị", icon: "iphone")) {
                LabeledContent("iOS", value: UIDevice.current.systemVersion)
                LabeledContent("Mẫu máy", value: UIDevice.current.model)
                LabeledContent("Phiên bản Aurora",
                               value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
            }
            Section {
                Text("Nếu có mục báo lỗi, chụp màn hình trang này gửi Friday là biết ngay hỏng ở đâu.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .auroraListStyle()
        .navigationTitle("Chẩn đoán")
    }
}
