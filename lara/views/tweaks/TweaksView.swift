//
//  TweaksView.swift
//  lara
//
//  Created by lunginspector on 5/3/26.
//

import SwiftUI

struct TweaksView: View {
    @AppStorage("logsdisplaymode") private var selectedlogsdisplaymode: logsdisplaymode = .toolbar
    @ObservedObject var mgr: laramgr
    
    var body: some View {
        NavigationStack {
            List {
                AuroraSafeModeSection()
                Section(header: HeaderLabel(text: "Aurora", icon: "sparkles")) {
                    NavigationLink(destination: AuroraSnowSettingsView()) {
                        Label("Chỉnh tuyết", systemImage: "snowflake")
                    }
                    NavigationLink(destination: AuroraBackupView()) {
                        Label("Sao lưu / khôi phục cấu hình", systemImage: "externaldrive.badge.timemachine")
                    }
                    NavigationLink(destination: AuroraDiagnosticsView()) {
                        Label("Chẩn đoán", systemImage: "stethoscope")
                    }
                }
                Section {
                    // Snow chỉ cần Run Exploit + Initialize RemoteCall,
                    // KHÔNG cần Initialize System (đúng như Lara gốc).
                    NavigationLink(destination: LaraLoaderScreen()) {
                        Label {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Snow & Hiệu ứng").font(.headline)
                                Text(mgr.rcready
                                     ? "Tuyết rơi, IconBounce, xem trước rồi áp dụng"
                                     : "Cần: Run Exploit → Initialize RemoteCall (không cần Initialize System)")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: mgr.rcready ? "slider.horizontal.3" : "lock.fill")
                        }
                        .frame(minHeight: 52)
                    }
                    .disabled(!mgr.rcready)
                    .accessibilityIdentifier("tweakLoader")
                }
                deviceTools.disabled(!mgr.dsready || mgr.sceneTransitioning)
            }
            .navigationTitle("Của Tiến")
            .auroraListStyle()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedlogsdisplaymode == .toolbar {
                        Button(action: {
                            mgr.showLogs.toggle()
                        }) {
                            Image(systemName: "terminal")
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder private var deviceTools: some View {
        Section(header: HeaderLabel(text: "Màn hình chính", icon: "house")) {
            NavigationLink("RemoteCall Customizer", destination: RemoteView(mgr: mgr))
                .disabled(!mgr.rcready)
            NavigationLink("Trang trí màn hình chính", destination: AuroraHomeDecorView(mgr: mgr).riskyGate("Trang trí màn hình chính", RiskyText.homeDecor))
                .disabled(!mgr.rcready)
            NavigationLink("Liquid Glass", destination: LiquidGlassView().riskyGate("Liquid Glass Dock", RiskyText.liquidGlassDock))
                .disabled(!mgr.vfsready)
            NavigationLink("SpringBoard Customizer", destination: SpringBoardView(mgr: mgr))
                .disabled(!mgr.vfsready)
            NavigationLink("Fluidity", destination: FluidityTweakView(mgr: mgr))
                .disabled(!mgr.rcready)
        }

        Section(header: HeaderLabel(text: "Màn hình khóa", icon: "lock")) {
            NavigationLink("Passcode của Tiến", destination: PasscodeView(mgr: mgr))
                .disabled(!mgr.sbxready)
        }

        Section(header: HeaderLabel(text: "Ứng dụng", icon: "app")) {
            NavigationLink("Card Overwrite", destination: CardView())
                .disabled(!mgr.vfsready)
                .disabled(!mgr.sbxready)
            NavigationLink("3 App Bypass", destination: AppsView())
                .disabled(!mgr.sbxready)
                .disabled(!mgr.sbxready)
            NavigationLink("JIT Enabler", destination: JitView())
                .disabled(!mgr.sbxready)
            NavigationLink(L("Camera Tweaks"), destination: CameraTweaksView(mgr: mgr))
                .disabled(!mgr.sbxready && !mgr.vfsready)
        }

        Section(header: HeaderLabel(text: "Giao diện", icon: "eye")) {
            NavigationLink(L("Animation Tweaks"), destination: AnimationTweaksView(mgr: mgr))
                .disabled(!mgr.sbxready && !mgr.vfsready)
            NavigationLink("dirtyZero", destination: dirtyZeroView())
                .disabled(!mgr.vfsready)
            NavigationLink("Show Hidden Icons", destination: ShowHiddenIconsView(mgr: mgr))
                .disabled(!mgr.sbxready && !mgr.vfsready)
                .disabled(!mgr.sbxready)
            NavigationLink("Font Sriracha", destination: FontPicker(mgr: mgr))
                .disabled(!mgr.vfsready)
            NavigationLink("SystemColor Patcher", destination: SystemColor(mgr: mgr))
                .disabled(!mgr.sbxready || !mgr.vfsready)
        }

        Section(header: HeaderLabel(text: "Hệ thống", icon: "gear")) {
            NavigationLink(L("System Tweaks"), destination: SystemTweaksView(mgr: mgr))
                .disabled(!mgr.sbxready && !mgr.vfsready)
                .disabled(!mgr.sbxready && !mgr.vfsready)
                .disabled(!mgr.sbxready)
            NavigationLink("Custom Overwrite", destination: CustomView(mgr: mgr).riskyGate("Custom Overwrite", RiskyText.customOverwrite))
                .disabled(!mgr.vfsready)
            NavigationLink("OTA Updates", destination: OTAView(mgr: mgr))
        }

        Section(header: HeaderLabel(text: "Theme & Trạng thái", icon: "shippingbox")) {
            NavigationLink("Dock, bố cục, màn hình khóa", destination: CyanideHomeTweaksView(mgr: mgr))
                .disabled(!mgr.dsready)
            NavigationLink("Pin %, theme icon, trạng thái", destination: CyanideStatusHubView(mgr: mgr))
                .disabled(!mgr.dsready)
            NavigationLink("Công cụ & script", destination: CyanideToolsView())
                .disabled(!mgr.dsready)
        }


        NavigationLink("Công cụ thêm", destination: ToolsView())
    }
}
