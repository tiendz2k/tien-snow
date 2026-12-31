import SwiftUI

/// Cổng cảnh báo cho mục rủi ro: hiện cảnh báo tiếng Việt, chỉ mở khi bấm Tiếp tục.
struct RiskyGateView<Content: View>: View {
    let title: String
    let risk: String
    @ViewBuilder let content: () -> Content
    @State private var confirmed = false
    @State private var confirmUnlock = false
    @AppStorage(AuroraSafeMode.showRiskyKey) private var showRisky = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if confirmed {
                content()
            } else if !AuroraSafeMode.riskyVisible {
                VStack(spacing: 14) {
                    Image(systemName: "lock.shield.fill")
                        .font(.largeTitle).foregroundStyle(AuroraTheme.accent)
                    Text("Mục rủi ro đang bị khoá")
                        .font(.headline)
                    Text("Chế độ an toàn đang bật. Mục “\(title)” có thể làm máy treo hoặc phải khởi động lại để khôi phục.")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Mở mục rủi ro", role: .destructive) { confirmUnlock = true }
                    Button("Quay lại") { dismiss() }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AuroraBackground())
                .alert("⚠️ Mở mục rủi ro?", isPresented: $confirmUnlock) {
                    Button("Huỷ", role: .cancel) { }
                    Button("Mở mục rủi ro", role: .destructive) { showRisky = true }
                } message: {
                    Text("Sau khi mở, các mục rủi ro sẽ hiện kèm cảnh báo riêng trước khi vào. Snow và font sẽ mất nếu máy khởi động lại.")
                }
            } else {
                // Cảnh báo hiện trực tiếp trong màn hình, không dùng
                // alert gắn cứng trên nền trong suốt: alert đó có thể
                // không trình được lúc chuyển màn hình, để lại nền đen.
                ScrollView {
                    VStack(spacing: 14) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.largeTitle).foregroundStyle(.orange)
                        Text("⚠️ Cảnh báo rủi ro: \(title)")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                        Text("\(risk)\n\nNếu máy treo, respring liên tục hoặc giao diện lỗi, hãy khởi động lại iPhone để khôi phục. Snow và font sẽ mất sau khi khởi động lại, cần áp lại. Sao lưu máy trước khi dùng mục này.")
                            .font(.subheadline).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Tiếp tục", role: .destructive) { confirmed = true }
                            .buttonStyle(.borderedProminent)
                        Button("Huỷ", role: .cancel) { dismiss() }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AuroraBackground())
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

extension View {
    func riskyGate(_ title: String, _ risk: String) -> some View {
        RiskyGateView(title: title, risk: risk) { self }
    }
}

enum RiskyText {
    static let homeDecor = "Trang trí màn hình chính sửa giao diện SpringBoard qua RemoteCall. Áp sai thứ tự hoặc khi RemoteCall chưa ổn định có thể làm SpringBoard treo hoặc máy khởi động lại. Hãy chạy Initialize System rồi Initialize RemoteCall trước, áp từng mục một."
    static let gestalt = "MobileGestalt thay đổi định danh và khả năng phần cứng của máy. Bật sai có thể làm giao diện vỡ, app lỗi, hao pin, hoặc phải khôi phục máy."
    static let customOverwrite = "Custom Overwrite ghi đè bất kỳ file hệ thống nào. Ghi sai file có thể làm máy treo, respring liên tục hoặc không khởi động được giao diện."
    static let varClean = "VarClean xoá file trong vùng hệ thống. Xoá nhầm có thể làm mất dữ liệu hoặc app hệ thống hoạt động sai."
    static let flagFlipper = "Flag Flipper bật các cờ nội bộ chưa kiểm chứng của iOS, có thể gây treo máy và lỗi khó đoán."
    static let decrypt = "App Decrypt giải mã ứng dụng đã cài, tốn pin, nóng máy và có thể làm app bị treo."
    static let unblacklist = "Unblacklist xoá danh sách chặn định danh máy, ảnh hưởng tới kích hoạt và dịch vụ Apple."
    static let screenTime = "Tắt Screen Time sẽ dừng các tiến trình quản lý thời gian và chia sẻ gia đình, cần khởi động lại để áp dụng."
    static let darkBoard = "DarkBoard đang ở trạng thái thử nghiệm/hỏng, có thể làm icon biến mất hoặc SpringBoard treo."
    static let liquidGlassDock = "Tắt Liquid Glass trên Dock có thể làm nền Dock xám đặc, xấu hơn mặc định và cần respring."
    static let iPadDock = "iPad Dock chưa hỗ trợ tốt trên iOS 27, có thể không hiện gì hoặc làm SpringBoard respring."
    static let jsTweak = "Script JavaScript chạy trực tiếp trong SpringBoard. Script lỗi có thể làm máy respring liên tục, như lần thử ẩn Dock trước đây."
    static let gravityCylinder = "Gravity và Cylinder tác động lên toàn bộ icon, có thể làm icon chồng chéo, treo SpringBoard khoảng vài giây hoặc respring."
}
