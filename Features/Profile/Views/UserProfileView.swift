//
//  UserProfileView.swift
//  VedadTeamApp
//

import SwiftUI

struct UserProfileView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var displayName: String = ""
    @State private var bio: String = ""
    @State private var isSaving = false
    @State private var statusMessage: String?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.07, blue: 0.12),
                    Color(red: 0.08, green: 0.12, blue: 0.21),
                    Color(red: 0.04, green: 0.06, blue: 0.10)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 260, height: 260)
                .blur(radius: 85)
                .offset(x: -120, y: -220)
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    // Top bar
                    HStack {
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                viewModel.screen = .lobby
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                Text("Lobby")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Spacer()

                        Text("Profile")
                            .font(.headline.bold())
                            .foregroundColor(.white)

                        Spacer()

                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                viewModel.screen = .settings
                            }
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(.cyan)
                                .padding(9)
                                .background(.ultraThinMaterial)
                                .overlay(
                                    Circle().stroke(Color.white.opacity(0.2), lineWidth: 1)
                                )
                                .clipShape(Circle())
                        }
                    }

                    // Telegram-style Avatar Picker Card
                    VStack(spacing: 12) {
                        TelegramAvatarPickerView()
                            .environmentObject(viewModel)

                        if let user = viewModel.currentUser {
                            HStack(spacing: 8) {
                                RoleBadge(text: user.role.rawValue.uppercased(), tint: .cyan)
                                if user.isVerified {
                                    RoleBadge(text: "VERIFIED", tint: .blue)
                                }
                                if user.isPremium {
                                    RoleBadge(text: "PREMIUM", tint: .yellow)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    // Editable Profile Fields
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Edit Info")
                            .font(.subheadline.bold())
                            .foregroundColor(.white.opacity(0.85))

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Display Name")
                                .font(.caption.monospaced())
                                .foregroundColor(.white.opacity(0.6))
                            TextField("Display name", text: $displayName)
                                .padding(13)
                                .background(Color.black.opacity(0.35))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .foregroundColor(.white)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Bio")
                                .font(.caption.monospaced())
                                .foregroundColor(.white.opacity(0.6))
                            TextField("Write a short bio...", text: $bio, axis: .vertical)
                                .lineLimit(2...4)
                                .padding(13)
                                .background(Color.black.opacity(0.35))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .foregroundColor(.white)
                        }

                        if let statusMessage {
                            Text(statusMessage)
                                .font(.caption.monospaced())
                                .foregroundColor(.green.opacity(0.95))
                        }

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(.caption.monospaced())
                                .foregroundColor(.red.opacity(0.95))
                        }

                        Button {
                            let trimmedName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
                            let trimmedBio = bio.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmedName.isEmpty else { return }

                            isSaving = true
                            statusMessage = nil
                            Task {
                                await viewModel.updateProfile(displayName: trimmedName, bio: trimmedBio)
                                isSaving = false
                                if viewModel.errorMessage == nil {
                                    statusMessage = "Saved"
                                }
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if isSaving {
                                    ProgressView().tint(.black)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                }
                                Text(isSaving ? "Saving..." : "Save Changes")
                                    .font(.headline.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.cyan.opacity(0.9))
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(isSaving || displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(18)
                    .background(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 20)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            syncFieldsFromUser()
        }
        .onChange(of: viewModel.currentUser?.id) { _, _ in
            syncFieldsFromUser()
        }
    }

    private func syncFieldsFromUser() {
        displayName = viewModel.currentUser?.displayName ?? ""
        bio = viewModel.currentUser?.bio ?? ""
    }
}

private struct RoleBadge: View {
    let text: String
    let tint: Color

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundColor(tint)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(tint.opacity(0.14))
            .overlay(Capsule().stroke(tint.opacity(0.35), lineWidth: 1))
            .clipShape(Capsule())
    }
}
