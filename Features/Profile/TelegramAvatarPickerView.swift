//
//  TelegramAvatarPickerView.swift
//  VedadTeamApp
//

import SwiftUI
import PhotosUI
import UIKit

struct TelegramAvatarPickerView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var selectedItem: PhotosPickerItem?
    @State private var previewImage: UIImage?
    @State private var isUploading = false

    private var avatarURL: URL? {
        guard let raw = viewModel.currentUser?.profileImageURL, !raw.isEmpty else { return nil }
        if raw.hasPrefix("http") { return URL(string: raw) }
        return URL(string: APIConfig.baseURL + (raw.hasPrefix("/") ? raw : "/\(raw)"))
    }

    var body: some View {
        VStack(spacing: 14) {
            PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                ZStack(alignment: .bottomTrailing) {
                    Group {
                        if let previewImage {
                            Image(uiImage: previewImage)
                                .resizable()
                                .scaledToFill()
                        } else if let avatarURL {
                            AsyncImage(url: avatarURL) { phase in
                                switch phase {
                                case .success(let img):
                                    img.resizable().scaledToFill()
                                default:
                                    placeholderAvatar
                                }
                            }
                        } else {
                            placeholderAvatar
                        }
                    }
                    .frame(width: 108, height: 108)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.28), lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.35), radius: 14, y: 6)

                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 34, height: 34)
                            .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                        if isUploading {
                            ProgressView().scaleEffect(0.75)
                        } else {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                    .offset(x: 2, y: 2)
                }
            }
            .disabled(isUploading)
            .onChange(of: selectedItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    guard let data = try? await newItem.loadTransferable(type: Data.self),
                          let uiImage = UIImage(data: data),
                          let compressed = resizeAndCompress(uiImage) else { return }
                    previewImage = UIImage(data: compressed)
                    isUploading = true
                    await viewModel.uploadAvatar(imageData: compressed)
                    isUploading = false
                }
            }

            if let user = viewModel.currentUser {
                VStack(spacing: 2) {
                    Text(user.displayName)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text("@\(user.username)")
                        .font(.caption.monospaced())
                        .foregroundColor(.white.opacity(0.65))
                }
            }
        }
    }

    private var placeholderAvatar: some View {
        ZStack {
            LinearGradient(
                colors: [Color.cyan.opacity(0.55), Color.blue.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Text(String((viewModel.currentUser?.displayName.first ?? "U")).uppercased())
                .font(.system(size: 38, weight: .bold))
                .foregroundColor(.white)
        }
    }

    private func resizeAndCompress(_ image: UIImage, maxDimension: CGFloat = 800) -> Data? {
        let size = image.size
        let scale = min(maxDimension / max(size.width, size.height), 1.0)
        let targetSize = CGSize(width: size.width * scale, height: size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resized.jpegData(compressionQuality: 0.78)
    }
}
