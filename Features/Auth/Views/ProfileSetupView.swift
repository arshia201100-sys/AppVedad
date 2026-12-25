//
//  ProfileSetupView.swift
//  VedadTeamApp
//

import SwiftUI
import PhotosUI
import UIKit

struct ProfileSetupView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var displayName: String = ""
    @State private var username: String = ""
    @State private var bio: String = ""
    @State private var password: String = ""

    @State private var selectedAvatarItem: PhotosPickerItem?
    @State private var pendingAvatarData: Data?
    @State private var previewAvatar: UIImage?
    @State private var isSubmitting = false

    private var canSubmit: Bool {
        !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        username.trimmingCharacters(in: .whitespacesAndNewlines).count >= 3 &&
        password.count >= 6 &&
        !isSubmitting
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.07, blue: 0.12),
                    Color(red: 0.08, green: 0.13, blue: 0.22),
                    Color(red: 0.04, green: 0.06, blue: 0.10)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.blue.opacity(0.22))
                .frame(width: 280, height: 280)
                .blur(radius: 90)
                .offset(x: 110, y: -200)
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    HStack {
                        Button {
                            withAnimation { viewModel.screen = .teamCodeLogin }
                        } label: {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.white)
                                .padding(10)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("Profile Setup")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 36, height: 36)
                    }

                    Text("Enter name, username, password, and optional Telegram-style photo.")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.68))
                        .multilineTextAlignment(.center)

                    // Avatar Picker for Registration (uploads right after token is received)
                    PhotosPicker(selection: $selectedAvatarItem, matching: .images, photoLibrary: .shared()) {
                        ZStack(alignment: .bottomTrailing) {
                            Group {
                                if let previewAvatar {
                                    Image(uiImage: previewAvatar)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    ZStack {
                                        LinearGradient(
                                            colors: [Color.cyan.opacity(0.55), Color.blue.opacity(0.8)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                        Image(systemName: "person.crop.circle.badge.plus")
                                            .font(.system(size: 38))
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                            .frame(width: 102, height: 102)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.28), lineWidth: 1.5))

                            ZStack {
                                Circle()
                                    .fill(.ultraThinMaterial)
                                    .frame(width: 32, height: 32)
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(.cyan)
                            }
                        }
                    }
                    .onChange(of: selectedAvatarItem) { _, newItem in
                        guard let newItem else { return }
                        Task {
                            guard let data = try? await newItem.loadTransferable(type: Data.self),
                                  let uiImage = UIImage(data: data),
                                  let compressed = compressAvatar(uiImage) else { return }
                            pendingAvatarData = compressed
                            previewAvatar = UIImage(data: compressed)
                        }
                    }

                    VStack(spacing: 12) {
                        glassField("Display Name", text: $displayName)
                        glassField("Username (a-z, 0-9, _)", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        glassField("Bio", text: $bio)

                        SecureField("Password (min 6 chars)", text: $password)
                            .padding(14)
                            .background(Color.black.opacity(0.35))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.16), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .foregroundColor(.white)
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption.monospaced())
                            .foregroundColor(.red.opacity(0.95))
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        let cleanName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
                        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                        let cleanBio = bio.trimmingCharacters(in: .whitespacesAndNewlines)

                        isSubmitting = true
                        Task {
                            await viewModel.submitProfile(
                                displayName: cleanName,
                                username: cleanUser,
                                bio: cleanBio,
                                password: password
                            )

                            if viewModel.errorMessage == nil, let avatarData = pendingAvatarData {
                                await viewModel.uploadAvatar(imageData: avatarData)
                            }

                            isSubmitting = false
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if isSubmitting {
                                ProgressView().tint(.black)
                            } else {
                                Image(systemName: "paperplane.fill")
                            }
                            Text(isSubmitting ? "Submitting..." : "Submit Request")
                                .font(.headline.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(canSubmit ? Color.cyan.opacity(0.9) : Color.white.opacity(0.16))
                        .foregroundColor(canSubmit ? .black : .white.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(!canSubmit)
                }
                .padding(22)
                .background(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(.horizontal, 18)
                .padding(.vertical, 28)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func glassField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .padding(14)
            .background(Color.black.opacity(0.35))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.16), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .foregroundColor(.white)
    }

    private func compressAvatar(_ image: UIImage, maxDimension: CGFloat = 800) -> Data? {
        let size = image.size
        let scale = min(maxDimension / max(size.width, size.height), 1.0)
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: target)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.78)
    }
}
