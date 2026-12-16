import SwiftUI

// A clearly identified license activation screen, with a timer-inspired design.
struct LegacyLicenseActivationView: View {
    let onUnlock: (String) -> Void
    var isBusy: Bool = false
    var message: String? = nil

    @State private var key = ""
    @FocusState private var keyFocused: Bool

    private var cleanKey: String {
        key.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tchuxzff External filza")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                        Text("Ativação")
                            .font(.largeTitle.weight(.bold))
                        Text("Insira sua chave de acesso para continuar.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.10), lineWidth: 4)
                                .frame(width: 168, height: 168)
                            VStack(spacing: 8) {
                                Image(systemName: "timer")
                                    .font(.system(size: 30, weight: .light))
                                    .foregroundStyle(.green)
                                Text("00:06")
                                    .font(.system(size: 42, weight: .light, design: .monospaced))
                                    .monospacedDigit()
                            }
                        }
                        Text("Tempo de preparação")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Chave de acesso")
                            .font(.subheadline.weight(.semibold))
                        TextField("Digite sua KEY", text: $key)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.go)
                            .focused($keyFocused)
                            .privacySensitive()
                            .onSubmit { submit() }
                    }
                    .padding(18)
                    .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18))

                    HStack {
                        Button {
                            key = ""
                            keyFocused = false
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: "xmark")
                                    .font(.title2.weight(.medium))
                                Text("Limpar").font(.caption.weight(.medium))
                            }
                            .foregroundStyle(.secondary)
                            .frame(width: 82, height: 82)
                            .background(Color.white.opacity(0.09), in: Circle())
                        }
                        .disabled(isBusy)

                        Spacer()

                        Button(action: submit) {
                            VStack(spacing: 6) {
                                if isBusy {
                                    ProgressView().tint(.green)
                                } else {
                                    Image(systemName: "play.fill")
                                        .font(.title2.weight(.semibold))
                                }
                                Text(isBusy ? "Validando" : "Iniciar")
                                    .font(.caption.weight(.semibold))
                            }
                            .foregroundStyle(.green)
                            .frame(width: 82, height: 82)
                            .background(Color.green.opacity(0.17), in: Circle())
                        }
                        .disabled(isBusy || cleanKey.isEmpty)
                        .opacity(isBusy || cleanKey.isEmpty ? 0.65 : 1)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 12)

                    if let message, !message.isEmpty {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: 440)
                .padding(24)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func submit() {
        guard !cleanKey.isEmpty, !isBusy else { return }
        keyFocused = false
        onUnlock(cleanKey)
    }
}

struct LegacyActivationLoadingView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 28) {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.red)
                    .scaleEffect(2)
                    .padding(12)
                Text("Aguarde, carregando arquivos")
                    .font(.headline.weight(.medium))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
        }
        .preferredColorScheme(.dark)
    }
}
