//
//  UserProfileView.swift
//  VedadTeamApp
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct UserProfileView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var displayName: String = ""
    @State private var bio: String = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var previewImage: UIImage?
    @State private var isSaving = false
    @State private var statusMessage: String?

    private var isDark: Bool { viewModel.isDarkMode }

    private var avatarURL: URL? {
        guard let urlStr = viewModel.currentUser?.profileImageURL, !urlStr.isEmpty else {
            return nil
        }
        return URL(string: urlStr)
    }

    var body: some View {
        ZStack {
            LiquidGlassBackdrop(isDark: isDark)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    HStack {
                        Button {
                            viewModel.screen = .lobby
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
                        }
                        .buttonStyle(.plain)

                        Spacer()
                        Text("Profile").font(.headline.bold()).foregroundColor(.primary)
                        Spacer()
                        Color.clear.frame(width: 72, height: 32)
                    }

                    VStack(spacing: 14) {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            ZStack {
                                if let previewImage {
                                    Image(uiImage: previewImage)
                                        .resizable()
                                        .scaledToFill()
                                } else if let avatarURL {
                                    AsyncImage(url: avatarURL) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        Image(systemName: "person.crop.circle.badge.plus")
                                            .font(.system(size: 46))
                                            .foregroundColor(.primary)
                                    }
                                } else {
                                    Image(systemName: "person.crop.circle.badge.plus")
                                        .font(.system(size: 46))
                                        .foregroundColor(.primary)
                                }
                            }
                            .frame(width: 112, height: 112)
                            .clipShape(Circle())
                            .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
                        }
                        .background(photoObserver)

                        Text("هر فرمت عکسی مجاز است")
                            .font(.caption.monospaced())
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .liquidGlass(cornerRadius: 24, kind: .regular, isDark: isDark)

                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Display Name", text: $displayName)
                            .padding(14)
                            .liquidGlass(cornerRadius: 16, kind: .clear, isDark: isDark)
                            .foregroundColor(.primary)

                        TextField("Bio", text: $bio)
                            .padding(14)
                            .liquidGlass(cornerRadius: 16, kind: .clear, isDark: isDark)
                            .foregroundColor(.primary)

                        if let statusMessage {
                            Text(statusMessage)
                                .font(.caption.monospaced())
                                .foregroundColor(.primary)
                        }

                        Button {
                            let name = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !name.isEmpty else { return }
                            isSaving = true
                            statusMessage = nil
                            Task { @MainActor in
                                await viewModel.updateProfile(displayName: name, bio: bio)
                                isSaving = false
                                if viewModel.errorMessage == nil {
                                    statusMessage = "Saved"
                                }
                            }
                        } label: {
                            Text(isSaving ? "Saving..." : "Save Changes")
                                .font(.headline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Capsule().fill(isDark ? Color.white : Color.black))
                                .foregroundColor(isDark ? .black : .white)
                        }
                        .buttonStyle(.plain)
                        .disabled(isSaving)
                    }
                    .padding(18)
                    .liquidGlass(cornerRadius: 24, kind: .regular, isDark: isDark)
                }
                .padding(18)
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
        .onAppear {
            displayName = viewModel.currentUser?.displayName ?? ""
            bio = viewModel.currentUser?.bio ?? ""
        }
    }

    @ViewBuilder
    private var photoObserver: some View {
        if #available(iOS 17.0, *) {
            Color.clear
                .frame(width: 0, height: 0)
                .onChange(of: selectedPhotoItem) { _, newItem in
                    handleSelectedPhoto(newItem)
                }
        } else {
            Color.clear
                .frame(width: 0, height: 0)
                .onChange(of: selectedPhotoItem) { newItem in
                    handleSelectedPhoto(newItem)
                }
        }
    }

    private func handleSelectedPhoto(_ newItem: PhotosPickerItem?) {
        guard let newItem else { return }
        Task { @MainActor in
            if let data = try? await newItem.loadTransferable(type: Data.self), !data.isEmpty {
                let detectedType = newItem.supportedContentTypes.first ?? .image
                if let uiImg = UIImage(data: data) {
                    previewImage = uiImg
                }
                await viewModel.uploadAvatar(imageData: data, contentType: detectedType)
                if viewModel.errorMessage == nil {
                    statusMessage = "Photo updated"
                }
            }
        }
    }
}
