import SwiftUI

struct FakeSpotifyLoginView: View {
    var onUnlock: (String) -> Void
    var isBusy: Bool = false
    var message: String? = nil

    @State private var email = ""
    @FocusState private var focused: Bool

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 48)

                    // Spotify logo
                    Image(systemName: "waveform")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(Color.white.opacity(0.08), in: Circle())
                        .padding(.bottom, 20)

                    Text("Olá de novo")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.bottom, 28)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("E-mail")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white.opacity(0.7))

                        TextField("", text: $email)
                            .textFieldStyle(.plain)
                            .font(.system(size: 16))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .frame(height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
                            )
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .focused($focused)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)

                    Button {
                        let key = email.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !key.isEmpty else { return }
                        onUnlock(key)
                    } label: {
                        Text(isBusy ? "Verificando…" : "Continuar")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color(red: 0.12, green: 0.85, blue: 0.38), in: Capsule())
                    }
                    .disabled(isBusy || email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)

                    if let message, !message.isEmpty {
                        Text(message)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .padding(.bottom, 12)
                    }

                    Text("ou")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(.vertical, 12)

                    VStack(spacing: 10) {
                        fakeButton(icon: "phone.fill", text: "Continuar com um número de telefone")
                        fakeButton(icon: "g.circle.fill", text: "Continuar com o Google", iconColor: .red)
                        fakeButton(icon: "f.circle.fill", text: "Continuar com o Facebook", iconColor: .blue)
                        fakeButton(icon: "apple.logo", text: "Continuar com a Apple")
                    }
                    .padding(.horizontal, 24)

                    Spacer().frame(height: 32)

                    VStack(spacing: 8) {
                        Text("Não tem uma conta?")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.6))
                        Text("Inscrever-se")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                    }

                    Spacer().frame(height: 40)

                    Text("Este site é protegido pelo reCAPTCHA e está sujeito à Política de\nPrivacidade e aos Termos de Serviço do Google.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.4))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 24)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { focused = true }
    }

    private func fakeButton(icon: String, text: String, iconColor: Color = .white) -> some View {
        Button {
            // Does nothing
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(iconColor)
                    .frame(width: 24)
                Text(text)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(
                Capsule()
                    .stroke(Color.white.opacity(0.4), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
