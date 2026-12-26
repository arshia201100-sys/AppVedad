//
//  LobbyView.swift
//  VedadTeamApp
//

import SwiftUI

struct LobbyView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    private var memberCountText: String {
        let count = max(viewModel.members.count, viewModel.currentTeam?.memberIds.count ?? 0)
        return "\(count) Members"
    }

    var body: some View {
        ZStack {
            LiquidGlassBackdrop()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Lobby")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            if let user = viewModel.currentUser {
                                Text("@\(user.username) • \(user.role.rawValue.uppercased())")
                                    .font(.caption.monospaced())
                                    .foregroundColor(.cyan)
                            }
                        }
                        Spacer()

                        Button {
                            viewModel.screen = .userProfile
                        } label: {
                            Image(systemName: "person.crop.circle.fill")
                                .foregroundColor(.white)
                                .padding(11)
                                .liquidGlass(cornerRadius: 14, kind: .interactive, tint: .cyan)
                        }

                        Button {
                            viewModel.screen = .settings
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(.cyan)
                                .padding(11)
                                .liquidGlass(cornerRadius: 14, kind: .interactive, tint: .cyan)
                        }
                    }
                    .padding(.top, 10)

                    GlassRow(icon: "paperplane.fill", tint: .cyan, title: "Telegram Channel", subtitle: "@vedadX")
                    GlassRow(icon: "crown.fill", tint: .yellow, title: "Owner", subtitle: "@tikce")
                    GlassRow(icon: "tree.fill", tint: .green, title: "Team Bio", subtitle: viewModel.currentTeam?.bio ?? "Beat Team")

                    if viewModel.isTeamLoading {
                        HStack(spacing: 10) {
                            ProgressView().tint(.cyan)
                            Text("Syncing team data...")
                                .font(.caption.monospaced())
                                .foregroundColor(.white.opacity(0.75))
                            Spacer()
                        }
                        .padding(12)
                        .liquidGlass(cornerRadius: 14, kind: .clear, tint: .cyan)
                    }

                    if let teamErr = viewModel.teamErrorMessage {
                        HStack(spacing: 10) {
                            Text(teamErr)
                                .font(.caption.monospaced())
                                .foregroundColor(.red.opacity(0.95))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Button("Retry") {
                                if let teamId = viewModel.resolvedTeamId() {
                                    viewModel.scheduleTeamFetch(teamId: teamId)
                                }
                            }
                            .font(.caption.bold())
                            .foregroundColor(.cyan)
                        }
                        .padding(12)
                        .liquidGlass(cornerRadius: 14, kind: .clear, tint: .red)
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
                        .background(Color.cyan.opacity(0.9))
                        .foregroundColor(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(.dark)
        .task {
            if let teamId = viewModel.resolvedTeamId() {
                viewModel.scheduleTeamFetch(teamId: teamId)
            }
        }
    }
}

private struct GlassRow: View {
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(tint)
                .frame(width: 36, height: 36)
                .liquidGlass(cornerRadius: 11, kind: .clear, tint: tint)

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.bold()).foregroundColor(.white)
                Text(subtitle).font(.caption).foregroundColor(.white.opacity(0.7))
            }
            Spacer()
        }
        .padding(14)
        .liquidGlass(cornerRadius: 18, kind: .regular, tint: tint)
    }
}
