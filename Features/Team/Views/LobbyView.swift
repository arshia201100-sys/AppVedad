//
//  LobbyView.swift
//  VedadTeamApp
//

import SwiftUI

struct LobbyView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    private var isDark: Bool { viewModel.isDarkMode }

    private var memberCountText: String {
        let count = max(viewModel.members.count, viewModel.currentTeam?.memberIds.count ?? 0)
        return "\(count) Members"
    }

    var body: some View {
        ZStack {
            LiquidGlassBackdrop(isDark: isDark)

            ScrollView(showsIndicators: false) {
                NativeGlassContainer(spacing: 14) {
                    VStack(spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Lobby")
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                if let user = viewModel.currentUser {
                                    Text("@\(user.username) • \(user.role.rawValue.uppercased())")
                                        .font(.caption.monospaced())
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()

                            Button {
                                viewModel.screen = .userProfile
                            } label: {
                                Image(systemName: "person.crop.circle.fill")
                                    .foregroundColor(.primary)
                                    .padding(11)
                                    .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
                            }
                            .buttonStyle(.plain)

                            Button {
                                viewModel.screen = .settings
                            } label: {
                                Image(systemName: "gearshape.fill")
                                    .foregroundColor(.primary)
                                    .padding(11)
                                    .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 10)

                        GlassRow(icon: "paperplane.fill", isDark: isDark, title: "Telegram Channel", subtitle: "@vedadX")
                        GlassRow(icon: "crown.fill", isDark: isDark, title: "Owner", subtitle: "@tikce")
                        GlassRow(icon: "tree.fill", isDark: isDark, title: "Team Bio", subtitle: viewModel.currentTeam?.bio ?? "Beat Team")

                        if viewModel.isTeamLoading {
                            HStack(spacing: 10) {
                                ProgressView().tint(.primary)
                                Text("Syncing team data...")
                                    .font(.caption.monospaced())
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding(12)
                            .liquidGlass(cornerRadius: 16, kind: .clear, isDark: isDark)
                        }

                        if let teamErr = viewModel.teamErrorMessage {
                            HStack(spacing: 10) {
                                Text(teamErr)
                                    .font(.caption.monospaced())
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Button("Retry") {
                                    if let teamId = viewModel.resolvedTeamId() {
                                        viewModel.scheduleTeamFetch(teamId: teamId)
                                    }
                                }
                                .font(.caption.bold())
                                .foregroundColor(.primary)
                            }
                            .padding(12)
                            .liquidGlass(cornerRadius: 16, kind: .interactive, isDark: isDark)
                        }

                        Button {
                            viewModel.enterTeamScreen()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "door.left.hand.open")
                                Text("Enter Team (\(memberCountText))")
                                    .font(.headline.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Capsule().fill(isDark ? Color.white : Color.black))
                            .foregroundColor(isDark ? .black : .white)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
        .task {
            if let teamId = viewModel.resolvedTeamId() {
                viewModel.scheduleTeamFetch(teamId: teamId)
            }
        }
    }
}

private struct GlassRow: View {
    let icon: String
    var isDark: Bool = true
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(.primary)
                .frame(width: 38, height: 38)
                .liquidGlass(cornerRadius: 12, kind: .clear, isDark: isDark)

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.bold()).foregroundColor(.primary)
                Text(subtitle).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .liquidGlass(cornerRadius: 20, kind: .regular, isDark: isDark)
    }
}
