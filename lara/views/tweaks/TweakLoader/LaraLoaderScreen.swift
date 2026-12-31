import Combine
import SwiftUI
import TweakCore
import TweakUI

/// Uses the Tweaks tab's existing navigation stack. The session owns its host
/// and survives sheet presentation without a global manager or app entry point.
struct LaraLoaderScreen: View {
    @ObservedObject private var mgr = laramgr.shared
    @State private var session: TweakCore.LoaderSession?
    @State private var error: String?

    // Snow chỉ cần Run Exploit + Initialize RemoteCall, KHÔNG cần
    // Initialize System (đúng như Lara gốc trên máy thật).
    private var ready: Bool { mgr.rcready }

    var body: some View {
        Group {
            if !ready {
                VStack(spacing: 14) {
                    Image(systemName: "lock.shield.fill")
                        .font(.largeTitle).foregroundStyle(AuroraTheme.accent)
                    Text("Snow đang khoá")
                        .font(.headline)
                    Text("Chạy Run Exploit rồi Initialize RemoteCall ở trang chủ, xong mới bật Snow và bấm Áp dụng. Không cần Initialize System cho Snow đâu.")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    VStack(alignment: .leading, spacing: 6) {
                        Label(mgr.dsready ? "Run Exploit: xong" : "Run Exploit: chưa xong",
                              systemImage: mgr.dsready ? "checkmark.circle.fill" : "circle")
                        Label(mgr.rcready ? "Initialize RemoteCall: xong" : "Initialize RemoteCall: chưa xong",
                              systemImage: mgr.rcready ? "checkmark.circle.fill" : "circle")
                    }
                    .font(.subheadline)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AuroraBackground())
            } else if let session {
                TweakUI.TweakLoaderView(session: session) {
                    LaraLoaderCapabilities(session: session, copyIcons: LaraTweakHost.copyIcons)
                }
            } else if let error {
                VStack(spacing: 16) {
                    Label("Library unavailable", systemImage: "exclamationmark.folder")
                        .font(.headline)
                    Text(error).foregroundStyle(.secondary)
                    Button("Retry", action: open)
                }
                .padding()
            } else {
                ProgressView("Loading tweaks…").onAppear(perform: open)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(laramgr.shared.$rcready.removeDuplicates().dropFirst()) { _ in
            session?.objectWillChange.send()
        }
    }

    private func open() {
        do {
            let directory = URL.applicationSupportDirectory.appendingPathComponent("TweakLoader")
            let host = LaraTweakHost(runner: LaraSpringBoard(mgr: .shared))
            session = try TweakCore.LoaderSession(host: host, directory: directory)
            error = nil
        } catch {
            self.error = error.localizedDescription
        }
    }
}
