import SwiftUI
import Foundation
import UIKit
import AudioToolbox

/// Dashboard no estilo Rolyproxy external (base 3105) adaptado para 3106.
/// Abas: Principal / Visual / Perfil
/// Toggles aplicam/restauram pacotes .3105 ou .3106 via DevicePatchService.
struct ExternalDashboardView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var licenseManager: LicenseManager
    @EnvironmentObject private var patchStore: PatchProjectStore

    @State private var showSettings = false
    @State private var showLogs = false
    @State private var showCleaner = false
    @State private var showLicenseNotice = false
    @State private var patchOperationBusy = false
    @State private var patchMessage = "PRONTO — ESCOLHA UMA OPÇÃO"
    @State private var pescocoEnabled = false
    @State private var peitoEnabled = false
    @State private var pescocoAntEnabled = false
    @State private var peitoAntEnabled = false
    @State private var holoEnabled = false
    @State private var hsAltSeguroEnabled = false
    @State private var hsAltAntenaEnabled = false
    @State private var hsAltPescocoEnabled = false
    @State private var selectedTab = 0
    @State private var showSuccessToast = false
    @State private var successToastText = "Ativado com sucesso"
    @StateObject private var filesScanCoordinator = ScanCoordinator()
    @State private var filesTabSession = FilesTabSession()

    private let bannerURL = "https://i.imgur.com/m26MtyU.jpeg"

    /// Nomes canônicos — tenta .3106 e depois .3105
    private let packageCandidates: [String: [String]] = [
        "pescoco": ["pescoco.3106", "pescoco.3105"],
        "peito": ["peito.3106", "peito.3105"],
        "pscant": ["pscant.3106", "pscant.3105"],
        "ptatn": ["ptatn.3106", "ptatn.3105"],
        "holograma": ["holograma.3106", "holograma.3105"],
        "hsalt": ["hsalt.3105"],
        "hsaltoant": ["hsaltoant.3105"],
        "hsaltopsc": ["hsaltopsc.3105"]
    ]

    var body: some View {
        ZStack {
            ExternalBackdrop()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topHeader
                Group {
                    if selectedTab == 0 {
                        principalTab
                    } else if selectedTab == 1 {
                        filesTab
                    } else {
                        profileTab
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                bottomTabBar
            }

            if showLicenseNotice {
                licenseNoticeOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    .zIndex(20)
            }

            if showSuccessToast {
                VStack {
                    Spacer()
                    successToast
                        .padding(.horizontal, 22)
                        .padding(.bottom, 110)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(30)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSettings) {
            OnboardingView(deviceInfoOnly: true) {
                showSettings = false
            }
        }
        .sheet(isPresented: $showLogs) {
            LogView()
        }
        .sheet(isPresented: $showCleaner) {
            CleanerView()
        }
        .sheet(item: $patchStore.passwordRequest, onDismiss: patchStore.cancelUnlock) { _ in
            ExternalPatchUnlockPrompt(store: patchStore)
        }
        .onAppear {
            syncPatchStates()
        }
        .onChange(of: scenePhase) { phase in
            guard phase == .active, !patchOperationBusy else { return }
            syncPatchStates()
        }
        .onChange(of: patchStore.items.count) { _ in
            syncPatchStates()
        }
    }

    private var topHeader: some View {
        HStack(spacing: 12) {
            Image("SouzaAppLogo")
                .resizable()
                .scaledToFill()
                .frame(width: 42, height: 42)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1))
            Text("Rolyproxy external")
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(red: 0.08, green: 0.08, blue: 0.09).opacity(0.94))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    // MARK: - Home

    private var principalTab: some View {
        PatchProjectsView(
            onOpenSettings: { showSettings = true },
            onOpenLogs: { showLogs = true }
        )
    }

    private var homeTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                Text("Escolha sua opção de patch")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 2)

                Text("Ative uma opção para aplicar o arquivo configurado.")
                Text("Pacotes: \(patchStore.items.count)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.48))

                patchSection

                if hasActivePatch {
                    restoreOriginalButton
                }

                operationStatus
                usageWarning
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
    }

    private var visualTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                Text("Opções visuais")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 2)

                Text("Ative uma opção visual para aplicar o arquivo configurado.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.48))

                visualSection

                if hasActiveVisualPatch {
                    restoreOriginalButton
                }

                operationStatus
                usageWarning
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
    }

    private var profileTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                Text("Perfil")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 2)

                Button {
                    if let url = URL(string: "https://t.me/rolyproxy") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Telegram")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                            Text("@rolyproxy")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.white.opacity(0.4))
                    }
                    .padding(16)
                    .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
    }

    private var filesTab: some View {
        AppDataBrowserView(
            tabSession: $filesTabSession,
            onOpenSettings: { showSettings = true },
            
            dashboardMode: true
        )
        .environmentObject(filesScanCoordinator)
        .preferredColorScheme(.dark)
    }

    private var profileInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            profileRow(
                title: "STATUS",
                value: licenseManager.isActive ? "Licença ativa" : "Sem licença",
                icon: "checkmark.seal.fill"
            )
            profileRow(
                title: "EXPIRAÇÃO",
                value: licenseManager.formattedExpiration,
                icon: "calendar"
            )
            if let key = licenseManager.licenseKey {
                profileRow(
                    title: "CHAVE",
                    value: maskedLicenseKey(key),
                    icon: "key.fill",
                    monospaced: true
                )
            }
        }
        .padding(16)
        .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var developerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("DESENVOLVEDOR")
                .font(.system(size: 12, weight: .black, design: .rounded))
                .tracking(1.1)
                .foregroundStyle(.white)
                .padding(.bottom, 3)

            developerLink(
                title: "CANAL DO YOUTUBE",
                icon: "play.rectangle.fill",
                url: "https://www.youtube.com/@Rolyproxy"
            )

            developerLink(
                title: "Meu Telegram oficial",
                icon: "paperplane.fill",
                url: "https://t.me/TCHUXZFF"
            )
}
    }

    private func developerLink(title: String, icon: String, url: String) -> some View {
        Button {
            guard let destination = URL(string: url) else { return }
            UIApplication.shared.open(destination)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(ExternalTheme.accent)
                    .frame(width: 38, height: 38)
                    .background(ExternalTheme.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 11, style: .continuous))

                Text(title)
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.30))
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 62)
            .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var patchSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("OPÇÕES DE PATCH", icon: "gamecontroller.fill")

            patchToggleRow(
                title: "PESCOÇO SEGURO",
                icon: "scope",
                isOn: $pescocoEnabled,
                key: "pescoco"
            )

            patchToggleRow(
                title: "PEITO SEGURO",
                icon: "target",
                isOn: $peitoEnabled,
                key: "peito"
            )

            patchToggleRow(
                title: "HS ALTO SEGURO",
                icon: "arrow.up.circle.fill",
                isOn: $hsAltSeguroEnabled,
                key: "hsalt"
            )

            patchToggleRow(
                title: "HS ALTO + PESCOÇO SEGURO",
                icon: "arrow.up.circle.fill",
                isOn: $hsAltPescocoEnabled,
                key: "hsaltopsc"
            )

            // Aviso de restauração
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.yellow)
                Text("Nao se esqueça de clicar para restaurar os arquivos apos voce estiver no lobby, caso contrario, ban.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.yellow.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.yellow.opacity(0.55), lineWidth: 1.2)
            )
            .padding(.top, 6)

        }
    }

    private var visualSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("VISUAL", icon: "eye.fill")

            patchToggleRow(
                title: "PESCOÇO + ANT",
                icon: "antenna.radiowaves.left.and.right",
                isOn: $pescocoAntEnabled,
                key: "pscant"
            )

            patchToggleRow(
                title: "PEITO + ANT",
                icon: "antenna.radiowaves.left.and.right",
                isOn: $peitoAntEnabled,
                key: "ptatn"
            )

            patchToggleRow(
                title: "HS ALTO + ANTENA",
                icon: "antenna.radiowaves.left.and.right",
                isOn: $hsAltAntenaEnabled,
                key: "hsaltoant"
            )

            // Aviso de restauração
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.yellow)
                Text("Nao se esqueça de clicar para restaurar os arquivos apos voce estiver no lobby, caso contrario, ban.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.yellow.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.yellow.opacity(0.55), lineWidth: 1.2)
            )
            .padding(.top, 6)

        }
    }

    private func disabledHoloRow() -> some View {
        HStack(spacing: 13) {
            ExternalPistolIcon(size: 20, color: .gray)
                .frame(width: 40, height: 40)
                .background(Color.gray.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text("HOLO NAS ARMAS")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white.opacity(0.48))
                Text("Em desenvolvimento.")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.28))
            }

            Spacer()

            Text("BLOQUEADO")
                .font(.system(size: 9, weight: .black, design: .rounded))
                .tracking(0.6)
                .foregroundStyle(.white.opacity(0.25))
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 68)
        .background(Color.black.opacity(0.30), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.055), lineWidth: 1)
        )
    }

    private func patchToggleRow(
        title: String,
        subtitle: String = "",
        icon: String,
        isOn: Binding<Bool>,
        key: String
    ) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(isOn.wrappedValue ? .green : ExternalTheme.accent)
                .frame(width: 40, height: 40)
                .background(
                    (isOn.wrappedValue ? Color.green : ExternalTheme.accent).opacity(0.10),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.35))
                }
            }

            Spacer()

            Toggle(
                "",
                isOn: Binding(
                    get: { isOn.wrappedValue },
                    set: { _ in
                        togglePatch(key: key, state: isOn)
                    }
                )
            )
            .labelsHidden()
            .tint(.green)
            .disabled(patchOperationBusy)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 68)
        .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    isOn.wrappedValue ? Color.green.opacity(0.30) : Color.white.opacity(0.07),
                    lineWidth: 1
                )
        )
    }

    private var restoreOriginalButton: some View {
        Button {
            restoreOriginal()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.system(size: 18, weight: .bold))
                Text("RESTAURAR ORIGINAL")
                    .font(.system(size: 14, weight: .black, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                Capsule()
                    .fill(patchOperationBusy ? ExternalTheme.accent.opacity(0.4) : Color.green.opacity(0.85))
            )
        }
        .buttonStyle(.plain)
        .disabled(patchOperationBusy)
        .padding(.top, 4)
    }

    private var hasActivePatch: Bool {
        pescocoEnabled || peitoEnabled
    }

    private var hasActiveVisualPatch: Bool {
        pescocoAntEnabled || peitoAntEnabled || holoEnabled
    }

    private var operationStatus: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(patchOperationBusy ? Color.orange : Color.green)
                .frame(width: 8, height: 8)
            Text(patchMessage)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .lineLimit(2)
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var usageWarning: some View {
        Text("External Rolyproxy")
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(.white.opacity(0.65))
            .padding(.top, 4)
    }

    private var bannerView: some View {
        AsyncImage(url: URL(string: bannerURL)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            default:
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            }
        }
        .frame(height: 120)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var bottomTabBar: some View {
        HStack(spacing: 0) {
            tabButton(icon: "house.fill", title: "Principal", index: 0)
            tabButton(icon: "folder.fill", title: "Files", index: 1)
            tabButton(icon: "person.fill", title: "Perfil", index: 2)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(red: 0.08, green: 0.08, blue: 0.09).opacity(0.94))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.45), radius: 18, y: 8)
        )
        .padding(.horizontal, 18)
        .padding(.bottom, 10)
    }

    private func tabButton(icon: String, title: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
            }
            .foregroundStyle(selectedTab == index ? ExternalTheme.accent : .white.opacity(0.40))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }

    private var licenseNoticeOverlay: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 11) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(.green)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("ACESSO LIBERADO")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Sua KEY está ativa neste dispositivo")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.44))
                    }
                }

                Button {
                    withAnimation(.easeOut(duration: 0.2)) {
                        showLicenseNotice = false
                    }
                } label: {
                    Text("CONTINUAR")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(Color.green, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(22)
            .background(Color(red: 0.1, green: 0.1, blue: 0.11), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 28)
        }
    }

    private var successToast: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.green)
            Text(successToastText)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Spacer()
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 52)
        .background(Color.black.opacity(0.90), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(Color.green.opacity(0.30), lineWidth: 1)
        )
    }

    private func sectionHeader(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.system(size: 12, weight: .black, design: .rounded))
            .tracking(1.2)
            .foregroundStyle(ExternalTheme.accent)
            .padding(.top, 2)
    }

    private func profileRow(
        title: String,
        value: String,
        icon: String,
        monospaced: Bool = false
    ) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(ExternalTheme.accent)
                .frame(width: 32, height: 32)
                .background(ExternalTheme.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 9, weight: .black, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.38))
                Text(value)
                    .font(.system(size: 12, weight: .bold, design: monospaced ? .monospaced : .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer()
        }
        .padding(11)
        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private func maskedLicenseKey(_ key: String) -> String {
        guard key.count > 8 else { return key }
        return String(key.prefix(4)) + "••••" + String(key.suffix(4))
    }

    // MARK: - Patch logic

    private func findItem(for key: String) -> PatchLibraryItem? {
        guard let names = packageCandidates[key] else { return nil }
        return patchStore.items.first { item in
            names.contains { name in
                item.packageURL.lastPathComponent.caseInsensitiveCompare(name) == .orderedSame
            }
        }
    }

    private func isPatchActive(key: String) -> Bool {
        guard let item = findItem(for: key) else { return false }
        return DevicePatchService.latestReceipt(projectID: item.id) != nil
    }

    private func syncPatchStates() {
        pescocoEnabled = isPatchActive(key: "pescoco")
        peitoEnabled = isPatchActive(key: "peito")
        pescocoAntEnabled = isPatchActive(key: "pscant")
        peitoAntEnabled = isPatchActive(key: "ptatn")
        holoEnabled = isPatchActive(key: "holograma")
        hsAltSeguroEnabled = isPatchActive(key: "hsalt")
        hsAltAntenaEnabled = isPatchActive(key: "hsaltoant")
        hsAltPescocoEnabled = isPatchActive(key: "hsaltopsc")
    }

    private func setPatchState(key: String, enabled: Bool) {
        switch key {
        case "pescoco": pescocoEnabled = enabled
        case "peito": peitoEnabled = enabled
        case "pscant": pescocoAntEnabled = enabled
        case "ptatn": peitoAntEnabled = enabled
        case "holograma": holoEnabled = enabled
        case "hsalt": hsAltSeguroEnabled = enabled
        case "hsaltoant": hsAltAntenaEnabled = enabled
        case "hsaltopsc": hsAltPescocoEnabled = enabled
        default: break
        }
    }

    private func togglePatch(key: String, state: Binding<Bool>) {
        guard !patchOperationBusy else { return }
        let turningOn = !state.wrappedValue

        guard let item = findItem(for: key) else {
            patchMessage = "PACOTE NÃO ENCONTRADO — IMPORTE O .3106/.3105"
            return
        }

        guard let project = item.project else {
            patchStore.requestUnlock(for: item)
            patchMessage = "DESBLOQUEIE O PACOTE PARA CONTINUAR"
            return
        }

        patchOperationBusy = true
        patchMessage = turningOn ? "APLICANDO PATCH…" : "RESTAURANDO…"

        DispatchQueue.global(qos: .userInitiated).async {
            var resultOK = false
            do {
                if turningOn {
                    _ = try DevicePatchService.apply(project: project)
                    resultOK = true
                } else {
                    if let receipt = DevicePatchService.latestReceipt(projectID: item.id) {
                        try DevicePatchService.restore(receipt: receipt)
                        resultOK = true
                    }
                }
            } catch {
                log("patch toggle failed: \(String(describing: error))")
            }

            DispatchQueue.main.async {
                self.syncPatchStates()
                self.patchOperationBusy = false
                if resultOK {
                    self.setPatchState(key: key, enabled: turningOn)
                    self.patchMessage = turningOn ? "PATCH APLICADO" : "ORIGINAL RESTAURADO"
                    self.successToastText = turningOn ? "Ativado com sucesso" : "Original restaurado"
                    self.showSuccessToast = true
                    AudioServicesPlaySystemSound(1057)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation(.easeOut(duration: 0.2)) {
                            self.showSuccessToast = false
                        }
                    }
                } else {
                    self.patchMessage = "FALHA NA OPERAÇÃO"
                }
            }
        }
    }

    private func restoreOriginal() {
        guard !patchOperationBusy else { return }

        let keys = ["pescoco", "peito", "pscant", "ptatn", "holograma", "hsalt", "hsaltoant", "hsaltopsc"]
        let activeIDs: [UUID] = keys.compactMap { key in
            guard let item = findItem(for: key) else { return nil }
            guard DevicePatchService.latestReceipt(projectID: item.id) != nil else { return nil }
            return item.id
        }

        guard !activeIDs.isEmpty else {
            syncPatchStates()
            patchMessage = "NENHUM PATCH ATIVO"
            return
        }

        patchOperationBusy = true
        patchMessage = "RESTAURANDO ARQUIVO ORIGINAL…"

        DispatchQueue.global(qos: .userInitiated).async {
            var success = true
            for id in activeIDs {
                guard let receipt = DevicePatchService.latestReceipt(projectID: id) else { continue }
                do {
                    try DevicePatchService.restore(receipt: receipt)
                } catch {
                    success = false
                    log("restore original failed: \(String(describing: error))")
                }
            }

            DispatchQueue.main.async {
                self.syncPatchStates()
                self.patchOperationBusy = false
                if success {
                    self.patchMessage = "ARQUIVO ORIGINAL RESTAURADO"
                    self.successToastText = "Original restaurado"
                    self.showSuccessToast = true
                    AudioServicesPlaySystemSound(1057)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation(.easeOut(duration: 0.2)) {
                            self.showSuccessToast = false
                        }
                    }
                } else {
                    self.patchMessage = "RESTAURAÇÃO PARCIAL — VERIFIQUE O STATUS"
                }
            }
        }
    }
}

// MARK: - Theme / helpers locais (não dependem do DesignSystem 3105)

enum ExternalTheme {
    static let accent = Color.white
}

struct ExternalBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.06, blue: 0.07),
                    Color(red: 0.04, green: 0.04, blue: 0.045),
                    Color(red: 0.02, green: 0.02, blue: 0.025)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            RadialGradient(
                colors: [
                    ExternalTheme.accent.opacity(0.18),
                    ExternalTheme.accent.opacity(0.05),
                    .clear
                ],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 320
            )
            RadialGradient(
                colors: [
                    Color.white.opacity(0.04),
                    .clear
                ],
                center: .bottomLeading,
                startRadius: 10,
                endRadius: 280
            )
        }
        .ignoresSafeArea()
    }
}

struct ExternalPatchUnlockPrompt: View {
    @ObservedObject var store: PatchProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Desbloquear pacote")
                    .font(.title2.bold())
                SecureField("Senha", text: $password)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                Button("Desbloquear") {
                    store.unlock(password: password)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        store.cancelUnlock()
                        dismiss()
                    }
                }
            }
        }
    }
}


struct ExternalPistolIcon: View {
    var size: CGFloat = 18
    var color: Color = .gray

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            func x(_ v: CGFloat) -> CGFloat { v / 24 * w }
            func y(_ v: CGFloat) -> CGFloat { v / 24 * h }

            var barrel = Path()
            barrel.addRoundedRect(in: CGRect(x: x(3), y: y(8), width: x(14), height: y(4)), cornerSize: CGSize(width: 1, height: 1))
            context.fill(barrel, with: .color(color))

            var body = Path()
            body.addRoundedRect(in: CGRect(x: x(3), y: y(11), width: x(8), height: y(6)), cornerSize: CGSize(width: 1.5, height: 1.5))
            context.fill(body, with: .color(color))

            var grip = Path()
            grip.addRoundedRect(in: CGRect(x: x(4), y: y(15), width: x(5), height: y(6)), cornerSize: CGSize(width: 1, height: 1))
            context.fill(grip, with: .color(color))
        }
        .frame(width: size, height: size)
    }
}


// MARK: - Text-only public announcements

private struct ExternalSystemNotice: Decodable, Identifiable {
    let id: Int
    let title: String
    let message: String
    let created_at: TimeInterval
    let url: String?

    var accessURL: URL? {
        guard let url, url.count <= 1024,
              url.rangeOfCharacter(from: .whitespacesAndNewlines.union(.controlCharacters)) == nil,
              !url.contains("\\"),
              let components = URLComponents(string: url),
              components.scheme?.lowercased() == "https",
              let host = components.host, !host.isEmpty,
              components.user == nil, components.password == nil,
              components.port == nil || components.port == 443 else { return nil }
        return components.url
    }
}

@MainActor
private final class ExternalNoticeStore: ObservableObject {
    private static let endpoint = URL(string: "https://souzakeys.duckdns.org/app-notices/v1/notices")!
    private static let readKey = "external.notices.read.v1"
    private static let hiddenKey = "external.notices.hidden.v1"

    @Published private(set) var items: [ExternalSystemNotice] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorText: String?
    @Published private var readIDs = Set(UserDefaults.standard.array(forKey: ExternalNoticeStore.readKey) as? [Int] ?? [])
    @Published private var hiddenIDs = Set(UserDefaults.standard.array(forKey: ExternalNoticeStore.hiddenKey) as? [Int] ?? [])
    @Published private var dismissedThisSession: Set<Int> = []

    var unreadCount: Int { items.filter { !readIDs.contains($0.id) }.count }
    var popupNotice: ExternalSystemNotice? {
        guard let newest = items.first,
              !hiddenIDs.contains(newest.id),
              !dismissedThisSession.contains(newest.id) else { return nil }
        return newest
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            var request = URLRequest(url: Self.endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: request)
            try Task.checkCancellation()
            guard let http = response as? HTTPURLResponse, http.statusCode == 200, data.count <= 512_000 else {
                throw URLError(.badServerResponse)
            }
            let result = try JSONDecoder().decode([ExternalSystemNotice].self, from: data)
            items = Array(result.sorted { $0.id > $1.id }.prefix(30))
            errorText = nil
        } catch {
            if !Task.isCancelled {
                errorText = "Não foi possível consultar os avisos. Tente novamente."
            }
        }
    }

    func markAllRead() {
        readIDs.formUnion(items.map(\.id))
        UserDefaults.standard.set(Array(readIDs), forKey: Self.readKey)
    }

    func dismiss(_ notice: ExternalSystemNotice, permanently: Bool) {
        dismissedThisSession.insert(notice.id)
        readIDs.insert(notice.id)
        UserDefaults.standard.set(Array(readIDs), forKey: Self.readKey)
        if permanently {
            hiddenIDs.insert(notice.id)
            UserDefaults.standard.set(Array(hiddenIDs), forKey: Self.hiddenKey)
        }
    }
}

private struct ExternalNoticePopup: View {
    let notice: ExternalSystemNotice
    let onClose: (Bool) -> Void
    @State private var hideAgain = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture {}
            VStack(spacing: 18) {
                HStack {
                    Text("COMUNICADO OFICIAL")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(.red)
                    Spacer()
                    Button { onClose(hideAgain) } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Fechar aviso")
                }
                Image(systemName: "megaphone.fill")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundStyle(Color.red)
                Text(verbatim: notice.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                ScrollView {
                    Text(verbatim: notice.message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .frame(maxHeight: 180)
                if let url = notice.accessURL {
                    ExternalNoticeAccessLink(url: url)
                }
                Toggle("Não mostrar este aviso novamente", isOn: $hideAgain)
                    .font(.footnote)
                    .tint(.red)
                Button { onClose(hideAgain) } label: {
                    Text("FECHAR AVISO")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.56, green: 0.04, blue: 0.09), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                Text("Rolyproxy")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(22)
            .frame(maxWidth: 360)
            .background(Color(red: 0.10, green: 0.10, blue: 0.12), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.red.opacity(0.30), lineWidth: 1))
            .padding(20)
        }
    }
}

private struct ExternalNoticeAccessLink: View {
    let url: URL

    var body: some View {
        VStack(spacing: 5) {
            Link(destination: url) {
                HStack(spacing: 8) {
                    Text("ACESSAR")
                        .font(.subheadline.bold())
                    Image(systemName: "arrow.up.right")
                        .font(.subheadline.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(.white)
                .background(Color(red: 0.56, green: 0.04, blue: 0.09), in: RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            if let host = url.host {
                Text(verbatim: host)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}

private struct ExternalNoticeHistory: View {
    @ObservedObject var store: ExternalNoticeStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if store.isLoading && store.items.isEmpty {
                        ProgressView("Consultando avisos…")
                            .frame(maxWidth: .infinity)
                    }
                    if let error = store.errorText {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    if store.items.isEmpty && !store.isLoading && store.errorText == nil {
                        Label("Nenhum comunicado publicado", systemImage: "bell")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                    ForEach(store.items) { notice in
                        VStack(alignment: .leading, spacing: 8) {
                            Label(notice.title, systemImage: "megaphone")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text(verbatim: notice.message)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            if let url = notice.accessURL {
                                ExternalNoticeAccessLink(url: url)
                            }
                            Text(Date(timeIntervalSince1970: notice.created_at).formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(20)
            }
            .background(Color.black)
            .navigationTitle("Notificações")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fechar") { dismiss() }
                }
            }
            .task {
                store.markAllRead()
                await store.refresh()
                if !Task.isCancelled { store.markAllRead() }
            }
            .refreshable {
                await store.refresh()
                store.markAllRead()
            }
        }
    }
}
