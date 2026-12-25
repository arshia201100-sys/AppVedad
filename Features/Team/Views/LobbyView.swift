//
//  LobbyView.swift
//  VedadTeamApp
//

import SwiftUI

struct LobbyView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var showAdminLoginSheet = false
    @State private var isRefreshing = false

    private var memberCountText: String {
        let count = max(viewModel.members.count, viewModel.currentTeam?.memberIds.count ?? 0)
        return "\(count) Members"
    }

    var body: some View {
        ZStack {
            LiquidGlassBackdrop()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Lobby")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            if let user = viewModel.currentUser {
                                Text("@\(user.username) • \(user.role.rawValue.uppercased())")
                                    .font(.caption.monospaced())
                                    .foregroundColor(.cyan.opacity(0.92))
                            }
                        }

                        Spacer()

                        Button {
                            viewModel.errorMessage = nil
                            showAdminLoginSheet = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "key.shield.fill")
                                Text("Admin Login")
                            }
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(glassSurface(cornerRadius: 14, tint: .cyan.opacity(0.14)))
                        }
                    }
                    .padding(.top, 8)

                    // Dax Link کاملاً حذف شد
                    GlassLobbyRow(icon: "paperplane.fill", tint: .cyan, title: "Telegram Channel", subtitle: "@vedadX")
                    GlassLobbyRow(icon: "person.badge.shield.checkmark.fill", tint: .teal, title: "Telegram Admin", subtitle: "@Tikce")
                    GlassLobbyRow(icon: "tree.fill", tint: .green, title: "Christmas Motion", subtitle: "Team Vedad")

                    // کارت شیشه‌ای تیم با شمارش واقعی
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(viewModel.currentTeam?.name ?? "Vedad Team")
                                .font(.headline.bold())
                                .foregroundColor(.white)
                            Spacer()
                            Text(memberCountText)
                                .font(.caption.monospaced())
                                .foregroundColor(.cyan)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.cyan.opacity(0.14))
                                .clipShape(Capsule())
                        }

                        Text(viewModel.currentTeam?.bio.isEmpty == false ? viewModel.currentTeam!.bio : "تیم اصلی وداد")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.72))
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(glassSurface(cornerRadius: 22, tint: .blue.opacity(0.12)))

                    // دکمه ورود به تیم
                    Button {
                        Task {
                            if let teamId = viewModel.currentTeam?.id ?? viewModel.currentUser?.teamId {
                                await viewModel.fetchTeamData(teamId: teamId)
                            }
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                viewModel.screen = .team
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "door.left.hand.open")
                            Text("Enter Team")
                                .font(.headline.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundColor(.white)
                        .background(
                            ZStack {
                                LinearGradient(
                                    colors: [Color.cyan.opacity(0.55), Color.blue.opacity(0.65)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.white.opacity(0.38), lineWidth: 1.2)
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: .cyan.opacity(0.28), radius: 18, y: 8)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 32)
            }
            .refreshable {
                isRefreshing = true
                await refreshLobby()
                isRefreshing = false
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showAdminLoginSheet) {
            AdminAccountLoginSheet(isPresented: $showAdminLoginSheet)
                .environmentObject(viewModel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .task {
            await refreshLobby()
        }
    }

    private func refreshLobby() async {
        if let teamId = viewModel.currentTeam?.id ?? viewModel.currentUser?.teamId {
            await viewModel.fetchTeamData(teamId: teamId)
        }
    }
}

private func glassSurface(cornerRadius: CGFloat, tint: Color = .clear) -> some View {
    ZStack {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(tint)
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .stroke(
                LinearGradient(
                    colors: [.white.opacity(0.34), .white.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
    }
}

private struct GlassLobbyRow: View {
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(tint.opacity(0.2))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .foregroundColor(tint)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.68))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundColor(.white.opacity(0.45))
        }
        .padding(14)
        .background(glassSurface(cornerRadius: 18, tint: tint.opacity(0.06)))
    }
}

struct AdminAccountLoginSheet: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Binding var isPresented: Bool

    @State private var username: String = ""
    @State private var password: String = ""
    @State private var isSubmitting = false

    var body: some View {
        ZStack {
            LiquidGlassBackdrop()

            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ورود اکانت آماده ادمین")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        Text("بدون ساخت حساب جدید، مستقیم با یوزرنیم و رمز وارد شو")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }

                TextField("Username (e.g. tikce)", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(14)
                    .background(glassSurface(cornerRadius: 14))
                    .foregroundColor(.white)

                SecureField("Password", text: $password)
                    .padding(14)
                    .background(glassSurface(cornerRadius: 14))
                    .foregroundColor(.white)

                if let err = viewModel.errorMessage {
                    Text(err)
                        .font(.caption.monospaced())
                        .foregroundColor(.red.opacity(0.95))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button {
                    let u = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                    guard !u.isEmpty, !password.isEmpty else { return }
                    isSubmitting = true
                    Task {
                        await viewModel.login(username: u, password: password)
                        isSubmitting = false
                        if viewModel.errorMessage == nil {
                            isPresented = false
                        }
                    }
                } label: {
                    HStack {
                        if isSubmitting {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "lock.open.fill")
                        }
                        Text(isSubmitting ? "Signing in..." : "Login as Admin")
                            .font(.headline.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        LinearGradient(colors: [.cyan.opacity(0.85), .blue.opacity(0.9)], startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .disabled(isSubmitting || username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)

                Spacer()
            }
            .padding(22)
        }
        .preferredColorScheme(.dark)
    }
}
