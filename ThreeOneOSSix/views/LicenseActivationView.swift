import SwiftUI

/// Tela de ativação de key no estilo EXTERNAL.
struct LicenseActivationView: View {
    var onUnlock: (String) -> Void
    var isBusy: Bool = false
    var message: String? = nil
    var onOpenCompatibility: (() -> Void)? = nil

    @State private var key = ""
    @FocusState private var focused: Bool

    private let storeURL = URL(string: "https://t.me/TCHUXZFF")!

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        onOpenCompatibility?()
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                Spacer(minLength: 24)

                VStack(spacing: 10) {
                    Image("SouzaAppLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityLabel("Tchuxzff")
                    Text("Tchuxzff External filza")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .tracking(2.4)
                        .foregroundStyle(.white.opacity(0.45))

                    Text("EXTERNAL")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                }
                .padding(.bottom, 36)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Chave de acesso")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))

                    TextField("Cole sua KEY aqui", text: $key)
                        .textFieldStyle(.plain)
                        .font(.system(size: 16, design: .monospaced))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color.white.opacity(0.06))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        )
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .focused($focused)
                }
                .padding(.horizontal, 24)

                if let message, !message.isEmpty {
                    Text(message)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .padding(.top, 14)
                }

                Button {
                    let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    onUnlock(trimmed)
                } label: {
                    Text(isBusy ? "Verificando…" : "Ativar licença")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            Capsule().fill(
                                isBusy || key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? Color(red: 0.45, green: 0.08, blue: 0.12)
                                : Color(red: 0.72, green: 0.08, blue: 0.14)
                            )
                        )
                }
                .disabled(isBusy || key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.top, 20)

                Spacer()

                VStack(spacing: 14) {
                    Text("Não tem KEY ou ela expirou?\nCompre direto na loja oficial.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                        .multilineTextAlignment(.center)

                    Button {
                        if let url = URL(string: "https://t.me/TCHUXZFF") {
                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "cart.fill")
                            Text("Fale com suporte")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(
                            Capsule()
                                .stroke(Color.white.opacity(0.35), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 36)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { focused = true }
    }
}

/// Tela de versões compatíveis (tema vermelho + banner do dashboard).
struct CompatibleVersionsView: View {
    var onClose: () -> Void

    private let bannerURL = "https://i.imgur.com/m26MtyU.jpeg"

    private let rows: [(String, String)] = [
        ("iOS 17", "17.0 – 17.7.x"),
        ("iOS 18", "18.0 – 18.7.1"),
        ("iOS 26", "26.0 – 26.7.2"),
        ("iOS 27", "27.0 – 27.2 (27.3 beta 1 build-gated)"),
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RadialGradient(
                colors: [Color(red: 0.55, green: 0.05, blue: 0.1).opacity(0.55), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Versões compatíveis")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    .buttonStyle(.plain)
                }

                AsyncImage(url: URL(string: bannerURL)) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06))
                    }
                }
                .frame(height: 110)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )

                Text("Dispositivos e builds suportados pelo Tchuxzff External filza")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))

                VStack(spacing: 10) {
                    ForEach(rows, id: \.0) { title, range in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(title)
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                Text(range)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.55))
                            }
                            Spacer()
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(Color(red: 0.85, green: 0.15, blue: 0.2))
                        }
                        .padding(14)
                        .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color(red: 0.72, green: 0.08, blue: 0.14).opacity(0.45), lineWidth: 1)
                        )
                    }
                }

                Spacer()
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
    }
}

/// Tela vermelha quando o iOS do aparelho não é suportado.
struct IncompatibleVersionView: View {
    var detail: String

    var body: some View {
        ZStack {
            Color(red: 0.45, green: 0.02, blue: 0.06).ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "xmark.octagon.fill")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(.white)
                Text("Versão incompatível")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// Tela curta de carregamento após key válida / reabertura do app.
struct ActivationLoadingView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 18) {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.white)
                    .scaleEffect(1.3)
                Text("Carregando arquivos…")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .preferredColorScheme(.dark)
    }
}
