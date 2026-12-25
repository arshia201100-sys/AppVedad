//
//  LoginHubView.swift
//  VedadTeamApp
//

import SwiftUI

struct LoginHubView: View {
    enum LoginTab: String, CaseIterable {
        case owner = "Owner"
        case member = "Member"
    }

    @EnvironmentObject var viewModel: AuthViewModel
    @State private var selectedTab: LoginTab = .owner

    // Owner (`tikce`)
    @State private var ownerUsername: String = "tikce"
    @State private var ownerPassword: String = ""

    // Member (Invite code flow)
    @State private var inviteCode: String = "org12-ZXVedadx"
    @State private var isValidating = false

    var body: some View {
        ZStack {
            LiquidGlassBackdrop()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    VStack(spacing: 6) {
                        Text("Vedad Team")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("انتخاب نوع ورود")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.68))
                    }
                    .padding(.top, 28)

                    Picker("Login Mode", selection: $selectedTab) {
                        ForEach(LoginTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(6)
                    .liquidGlass(cornerRadius: 16, kind: .regular, tint: .cyan)

                    if selectedTab == .owner {
                        ownerCard
                    } else {
                        memberCard
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption.monospaced())
                            .foregroundColor(.red.opacity(0.95))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .liquidGlass(cornerRadius: 14, kind: .clear, tint: .red)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var ownerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Owner Login", systemImage: "crown.fill")
                    .font(.headline.bold())
                    .foregroundColor(.cyan)
                Spacer()
                Text("tikce")
                    .font(.caption.monospaced())
                    .foregroundColor(.white.opacity(0.75))
            }

            TextField("Owner Username", text: $ownerUsername)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(14)
                .liquidGlass(cornerRadius: 14, kind: .clear)
                .foregroundColor(.white)

            SecureField("Password", text: $ownerPassword)
                .padding(14)
                .liquidGlass(cornerRadius: 14, kind: .clear)
                .foregroundColor(.white)

            Button {
                let u = ownerUsername.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                guard !u.isEmpty, !ownerPassword.isEmpty else { return }
                Task {
                    await viewModel.login(username: u, password: ownerPassword)
                }
            } label: {
                HStack {
                    if viewModel.isLoading { ProgressView().tint(.black) }
                    Text(viewModel.isLoading ? "Signing in..." : "Enter as Owner")
                        .font(.headline.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.cyan.opacity(0.92))
                .foregroundColor(.black)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(viewModel.isLoading || ownerPassword.isEmpty)
        }
        .padding(20)
        .liquidGlass(cornerRadius: 24, kind: .regular, tint: .cyan)
    }

    private var memberCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Member Invite", systemImage: "person.2.fill")
                .font(.headline.bold())
                .foregroundColor(.blue)

            TextField("Team Invite Code", text: $inviteCode)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(14)
                .liquidGlass(cornerRadius: 14, kind: .clear)
                .foregroundColor(.white)

            Button {
                isValidating = true
                Task {
                    let ok = await viewModel.validateTeamCode(inviteCode)
                    isValidating = false
                    if ok {
                        viewModel.setTeam(by: inviteCode)
                        viewModel.screen = .profileSetup
                    }
                }
            } label: {
                HStack {
                    if isValidating { ProgressView().tint(.white) }
                    Text(isValidating ? "Checking..." : "Continue as Member")
                        .font(.headline.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.blue.opacity(0.85))
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(isValidating || inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(20)
        .liquidGlass(cornerRadius: 24, kind: .regular, tint: .blue)
    }
}
