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

    var body: some View {
        ZStack {
            LiquidGlassBackdrop()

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
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .liquidGlass(cornerRadius: 12, kind: .interactive)
                        }
                        Spacer()
                        Text("Profile").font(.headline.bold()).foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 64, height: 32)
                    }

                    VStack(spacing: 14) {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            ZStack {
                                if let previewImage {
                                    Image(uiImage: previewImage)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    Image(systemName: "person.crop.circle.badge.plus")
                                        .font(.system(size: 46))
                                        .foregroundColor(.cyan)
                                }
                            }
                            .frame(width: 112, height: 112)
                            .clipShape(Circle())
                            .liquidGlass(cornerRadius: 56, kind: .interactive, tint: .cyan)
                        }
                        .onChange(of: selectedPhotoItem) { newItem in
                            guard let newItem else { return }
                            Task {
                                if let data = try? await newItem.loadTransferable(type: Data.self), !data.isEmpty {
                                    let detectedType = newItem.supportedContentTypes.first ?? .image
                                    if let uiImg = UIImage(data: data) {
                                        previewImage = uiImg
                                    }
                                    await viewModel.uploadAvatar(imageData: data, contentType: detectedType)
                                }
                            }
                        }

                        Text("هر فرمت عکسی مجاز است")
                            .font(.caption.monospaced())
                            .foregroundColor(.white.opacity(0.65))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .liquidGlass(cornerRadius: 22, kind: .regular, tint: .cyan)

                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Display Name", text: $displayName)
                            .padding(14)
                            .liquidGlass(cornerRadius: 14, kind: .clear)
                            .foregroundColor(.white)

                        TextField("Bio", text: $bio)
                            .padding(14)
                            .liquidGlass(cornerRadius: 14, kind: .clear)
                            .foregroundColor(.white)

                        if let statusMessage {
                            Text(statusMessage).font(.caption.monospaced()).foregroundColor(.green)
                        }

                        Button {
                            let name = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !name.isEmpty else { return }
                            isSaving = true
                            statusMessage = nil
                            Task {
                                await viewModel.updateProfile(displayName: name, bio: bio)
                                isSaving = false
                                if viewModel.errorMessage == nil { statusMessage = "Saved" }
                            }
                        } label: {
                            Text(isSaving ? "Saving..." : "Save Changes")
                                .font(.headline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.cyan.opacity(0.9))
                                .foregroundColor(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .disabled(isSaving)
                    }
                    .padding(18)
                    .liquidGlass(cornerRadius: 22, kind: .regular, tint: .cyan)
                }
                .padding(18)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            displayName = viewModel.currentUser?.displayName ?? ""
            bio = viewModel.currentUser?.bio ?? ""
        }
    }
}
