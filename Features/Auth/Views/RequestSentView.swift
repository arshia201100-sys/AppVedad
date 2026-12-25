//
//  RequestSentView.swift
//  VedadTeamApp
//

import SwiftUI

struct RequestSentView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    private var isPrivileged: Bool {
        viewModel.isSuperAdmin || viewModel.isCurrentUserAdmin
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.07, blue: 0.12),
                    Color(red: 0.08, green: 0.13, blue: 0.21)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.green.opacity(0.16))
                        .frame(width: 82, height: 82)
                    Image(systemName: isPrivileged ? "crown.fill" : "checkmark.circle.fill")
                        .font(.system(size: 38))
                        .foregroundColor(isPrivileged ? .yellow : .green)
                }

                Text(isPrivileged ? "Owner Access Active" : "Request Sent")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text(
                    isPrivileged
                    ? "حساب مالک/ادمین شما با موفقیت فعال شد. مستقیم وارد لابی شوید."
                    : "Your request has been sent to the team admin. Wait for approval."
                )
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.72))
                .multilineTextAlignment(.center)

                Button {
                    Task {
                        if let teamId = viewModel.currentTeam?.id ?? viewModel.currentUser?.teamId {
                            await viewModel.fetchTeamData(teamId: teamId)
                        }
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            viewModel.screen = .lobby
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.right")
                        Text("Go to Lobby")
                            .font(.headline.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.cyan.opacity(0.88))
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(26)
            .background(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 26)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 26))
            .padding(.horizontal, 24)
        }
        .preferredColorScheme(.dark)
    }
}
