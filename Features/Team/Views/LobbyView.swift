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
            // پس‌زمینه دارک با هاله‌های ملایم برای نمایش واقعی افکت شیشه‌ای
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.07, blue: 0.12),
                    Color(red: 0.09, green: 0.12, blue: 0.20),
                    Color(red: 0.04, green: 0.06, blue: 0.10)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 260, height: 260)
                .blur(radius: 80)
                .offset(x: -110, y: -220)
                .allowsHitTesting(false)

            Circle()
                .fill(Color.blue.opacity(0.22))
                .frame(width: 300, height: 300)
                .blur(radius: 95)
                .offset(x: 130, y: 240)
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    // هدر + دکمه ورود اکانت آماده ادمین
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Lobby")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(.white)

                            if let user = viewModel.currentUser {
                                Text("@\(user.username) • \(user.role.rawValue.uppercased())")
                                    .font(.caption.monospaced())
                                    .foregroundColor(.cyan.opacity(0.9))
                            }
                        }

                        Spacer()

                        Button {
                            showAdminLoginSheet = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "key.shield.fill")
                                Text("Admin Login")
                            }
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.top, 8)

                    // لینک‌ها و کارت‌های شیشه‌ای
                    GlassLobbyRow(icon: "paperplane.fill", tint: .cyan, title: "Telegram Channel", subtitle: "@vedadX")
                    GlassLobbyRow(icon: "link", tint: .blue, title: "Dax Link", subtitle: "daddyzeta (doxbin.net)")
                    GlassLobbyRow(icon: "person.badge.shield.checkmark.fill", tint: .teal, title: "Telegram Admin", subtitle: "@Tikce")
                    GlassLobbyRow(icon: "tree.fill", tint: .green, title: "Christmas Motion", subtitle: "Team Vedad")

                    // کارت تیم با شمارش واقعی اعضا
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(viewModel.currentTeam?.name ?? "Vedad Team")
                                .font(.headline.bold())
                                .foregroundColor(.white)
                            Spacer()
                            Text(memberCountText)
                                .font(.caption.monospaced())
                                .foregroundColor(.white.opacity(0.75))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Capsule())
                        }

                        Text(viewModel.currentTeam?.bio.isEmpty == false ? viewModel.currentTeam!.bio : "تیم اصلی وداد")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))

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
                        .padding(.vertical, 15)
                        .foregroundColor(.white)
                        .background(
                            LinearGradient(
                                colors: [Color.cyan.opacity(0.85), Color.blue.opacity(0.9)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.28), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: Color.cyan.opacity(0.25), radius: 14, y: 6)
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

private struct GlassLobbyRow: View {
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(tint.opacity(0.18))
                    .frame(width: 42, height: 42)
                Image(systemName: icon)
                    .foregroundColor(tint)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.65))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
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
            Color(red: 0.06, green: 0.08, blue: 0.13).ignoresSafeArea()

            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ورود اکانت آماده ادمین")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        Text("بدون ساخت حساب جدید، مستقیم با یوزرنیم و رمز وارد شو")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.65))
                    }
                    Spacer()
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }

                TextField("Username (e.g. admin_owner)", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(14)
                    .background(.ultraThinMaterial)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.18), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .foregroundColor(.white)

                SecureField("Password", text: $password)
                    .padding(14)
                    .background(.ultraThinMaterial)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.18), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .foregroundColor(.white)

                if let err = viewModel.errorMessage {
                    Text(err)
                        .font(.caption)
                        .foregroundColor(.red.opacity(0.95))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button {
                    let u = username.trimmingCharacters(in: .whitespacesAndNewlines)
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
                    .padding(.vertical, 14)
                    .background(Color.cyan.opacity(0.85))
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(isSubmitting || username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)

                Spacer()
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
    }
}
