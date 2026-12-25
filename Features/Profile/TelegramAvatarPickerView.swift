//
//  TelegramAvatarPickerView.swift
//  VedadTeamApp
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct TelegramAvatarPickerView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var selectedItem: PhotosPickerItem?
    @State private var localPreview: UIImage?
    @State private var isUploading = false

    private var avatarURL: URL? {
        guard let raw = viewModel.currentUser?.profileImageURL, !raw.isEmpty else { return nil }
        if raw.hasPrefix("http://") || raw.hasPrefix("https://") {
            return URL(string: raw)
        }
        let base = APIConfig.baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let path = raw.hasPrefix("/") ? raw : "/\(raw)"
        return URL(string: base + path)
    }

    var body: some View {
        VStack(spacing: 10) {
            PhotosPicker(selection: $selectedItem, matching: .images) {
                ZStack(alignment: .bottomTrailing) {
                    avatarCircle

                    Image(systemName: "camera.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black)
                        .padding(8)
                        .background(Color.cyan)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 1))
                        .offset(x: 2, y: 2)
                }
            }
            .disabled(isUploading)
            .onChange(of: selectedItem) { newItem in
                guard let newItem else { return }
                Task {
                    isUploading = true
                    defer { isUploading = false }

                    if let data = try? await newItem.loadTransferable(type: Data.self), !data.isEmpty {
                        let contentType = newItem.supportedContentTypes.first ?? .image
                        if let uiImage = UIImage(data: data) {
                            localPreview = uiImage
                        }
                        await viewModel.uploadAvatar(imageData: data, contentType: contentType)
                    }
                }
            }

            if isUploading {
                ProgressView("Uploading...")
                    .font(.caption.monospaced())
                    .tint(.cyan)
            }
        }
    }

    private var avatarCircle: some View {
        ZStack {
            if let localPreview {
                Image(uiImage: localPreview)
                    .resizable()
                    .scaledToFill()
            } else if let url = avatarURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholderIcon
                    }
                }
            } else {
                placeholderIcon
            }
        }
        .frame(width: 104, height: 104)
        .clipShape(Circle())
        .liquidGlass(cornerRadius: 52, kind: .interactive, tint: .cyan)
    }

    private var placeholderIcon: some View {
        Image(systemName: "person.fill")
            .font(.system(size: 40))
            .foregroundColor(.cyan.opacity(0.9))
    }
}
