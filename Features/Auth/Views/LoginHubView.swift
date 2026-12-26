//
//  LoginHubView.swift
//  VedadTeamApp
//

import SwiftUI

private enum LoginTab: String, CaseIterable {
    case member = "Invite Code"
    case owner = "Owner Login"
}

struct LoginHubView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var selectedTab: LoginTab = .member
    @State private var inviteCode: String = "org12-ZXVedadx"
    @State private var ownerUsername: String = "tikce"
    @State private var ownerPassword: String = ""
    @State private var localMessage: String?

    private var isDark: Bool { viewModel.isDarkMode }

    var body: some View {
        ZStack {
            LiquidGlassBackdrop(isDark: isDark)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    HStack {
                        Spacer()
                        Button {
                            viewModel.toggleDarkMode()
                        } label: {
                            Image(systemName: isDark ? "sun.max.fill" : "moon.fill")
                                .foregroundColor(.primary)
                                .padding(11)
                                .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 82, height: 82)
                                .overlay(Circle().stroke(Color.primary.opacity(0.15), lineWidth: 1))
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundColor(.primary)
                        }

                        Text("Vedad Team")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)

                        Text("Sign in with your team invite code or owner credentials")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    // سوییچ تب سیاه‌وسفید شیشه‌ای
                    HStack(spacing: 4) {
                        ForEach(LoginTab.allCases, id: \.self) { tab in
                            let active = selectedTab == tab
                            Button {
                                withAnimation(.snappy(duration: 0.2)) {
                                    selectedTab = tab
                                    localMessage = nil
                                }
                            } label: {
                                Text(tab.rawValue)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(active ? (isDark ? .black : .white) : .primary.opacity(0.75))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule().fill(active ? (isDark ? Color.white : Color.black) : Color.clear)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(4)
                    .liquidGlass(cornerRadius: 999, kind: .clear, isDark: isDark)

                    VStack(spacing: 14) {
                        if selectedTab == .member {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Team Invite Code")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.secondary)
                                TextField("org12-ZXVedadx", text: $inviteCode)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .padding(13)
                                    .liquidGlass(cornerRadius: 14, kind: .interactive, isDark: isDark)
                            }

                            Button {
                                Task { @MainActor in
                                    localMessage = nil
                                    let ok = await viewModel.validateTeamCode(inviteCode)
                                    if ok {
                                        viewModel.setTeam(by: inviteCode)
                                        viewModel.screen = .profileSetup
                                    } else {
                                        localMessage = viewModel.errorMessage ?? "Invalid team invite code"
                                    }
                                }
                            } label: {
                                monoActionButton(title: "Continue")
                            }
                            .disabled(viewModel.isLoading || inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        } else {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Username")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.secondary)
                                TextField("tikce", text: $ownerUsername)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .padding(13)
                                    .liquidGlass(cornerRadius: 14, kind: .interactive, isDark: isDark)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Password")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.secondary)
                                SecureField("Password", text: $ownerPassword)
                                    .padding(13)
                                    .liquidGlass(cornerRadius: 14, kind: .interactive, isDark: isDark)
                            }

                            Button {
                                Task { @MainActor in
                                    localMessage = nil
                                    await viewModel.login(username: ownerUsername, password: ownerPassword)
                                    if let err = viewModel.errorMessage {
                                        localMessage = err
                                    }
                                }
                            } label: {
                                monoActionButton(title: "Sign In")
                            }
                            .disabled(viewModel.isLoading || ownerUsername.isEmpty || ownerPassword.isEmpty)
                        }
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 22, kind: .regular, isDark: isDark)

                    if let msg = localMessage ?? viewModel.errorMessage, !msg.isEmpty {
                        Text(msg)
                            .font(.footnote)
                            .foregroundColor(isDark ? .white : .black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .liquidGlass(cornerRadius: 14, kind: .clear, isDark: isDark)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private func monoActionButton(title: String) -> some View {
        HStack(spacing: 8) {
            if viewModel.isLoading {
                ProgressView().tint(isDark ? .black : .white)
            }
            Text(title)
                .font(.headline.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Capsule().fill(isDark ? Color.white : Color.black))
        .foregroundColor(isDark ? .black : .white)
    }
}
