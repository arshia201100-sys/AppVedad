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
    private var tgBlue: Color {
        isDark ? Color(red: 0.39, green: 0.71, blue: 0.96) : Color(red: 0.00, green: 0.53, blue: 0.80)
    }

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
                                .foregroundColor(tgBlue)
                                .padding(10)
                                .liquidGlass(cornerRadius: 12, kind: .interactive, tint: tgBlue, isDark: isDark)
                        }
                    }
                    .padding(.top, 8)

                    // هدر مینیمال شبیه تلگرام
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(tgBlue.opacity(0.15))
                                .frame(width: 84, height: 84)
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 34, weight: .semibold))
                                .foregroundColor(tgBlue)
                        }

                        Text("Vedad Team")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)

                        Text("Sign in with your team invite code or owner credentials")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    // سوییچ تب
                    HStack(spacing: 4) {
                        ForEach(LoginTab.allCases, id: \.self) { tab in
                            let active = selectedTab == tab
                            Button {
                                withAnimation(.easeInOut(duration: 0.16)) {
                                    selectedTab = tab
                                    localMessage = nil
                                }
                            } label: {
                                Text(tab.rawValue)
                                    .font(.subheadline.weight(active ? .semibold : .medium))
                                    .foregroundColor(active ? .white : .secondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(active ? tgBlue : Color.clear)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(3)
                    .liquidGlass(cornerRadius: 13, kind: .clear, tint: tgBlue, isDark: isDark)

                    // فرم تب فعال
                    VStack(spacing: 14) {
                        if selectedTab == .member {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Team Invite Code")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.secondary)
                                TextField("org12-ZXVedadx", text: $inviteCode)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .padding(12)
                                    .liquidGlass(cornerRadius: 12, kind: .interactive, tint: tgBlue, isDark: isDark)
                            }

                            Button {
                                Task {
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
                                actionButtonLabel(title: "Continue")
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
                                    .padding(12)
                                    .liquidGlass(cornerRadius: 12, kind: .interactive, tint: tgBlue, isDark: isDark)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Password")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.secondary)
                                SecureField("Password", text: $ownerPassword)
                                    .padding(12)
                                    .liquidGlass(cornerRadius: 12, kind: .interactive, tint: tgBlue, isDark: isDark)
                            }

                            Button {
                                Task {
                                    localMessage = nil
                                    await viewModel.login(username: ownerUsername, password: ownerPassword)
                                    if let err = viewModel.errorMessage {
                                        localMessage = err
                                    }
                                }
                            } label: {
                                actionButtonLabel(title: "Sign In")
                            }
                            .disabled(viewModel.isLoading || ownerUsername.isEmpty || ownerPassword.isEmpty)
                        }
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 18, kind: .regular, tint: tgBlue, isDark: isDark)

                    if let msg = localMessage ?? viewModel.errorMessage, !msg.isEmpty {
                        Text(msg)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .liquidGlass(cornerRadius: 12, kind: .clear, tint: .red, isDark: isDark)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private func actionButtonLabel(title: String) -> some View {
        HStack(spacing: 8) {
            if viewModel.isLoading {
                ProgressView().tint(.white)
            }
            Text(title)
                .font(.headline.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(tgBlue)
        )
        .foregroundColor(.white)
    }
}
