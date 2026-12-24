//
//  ProfileSetupView.swift
//  VedadTeamApp
//

import SwiftUI

struct ProfileSetupView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var displayName: String = ""
    @State private var username: String = ""
    @State private var bio: String = ""
    @State private var password: String = ""
    @State private var isSending = false

    var body: some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            ScrollView {
                VStack(spacing: VedadSpacing.lg) {
                    Text(L10n.profileSetup)
                        .font(Font.Vedad.title2)
                    Text(L10n.setupDescription)
                        .font(Font.Vedad.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    VStack(spacing: VedadSpacing.md) {
                        TextField(L10n.displayNamePlaceholder, text: $displayName)
                            .textFieldStyle(.roundedBorder)
                        TextField(L10n.usernamePlaceholder, text: $username)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                        TextField(L10n.bioPlaceholder, text: $bio, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(2...4)

                        SecureField(L10n.newPasswordPlaceholder, text: $password)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal, VedadSpacing.lg)

                    GlassButton(title: L10n.submitRequestButton, icon: "paperplane.fill") {
                        isSending = true
                        Task {
                            await viewModel.submitProfile(displayName: displayName, username: username, bio: bio, password: password)
                            isSending = false
                        }
                    }
                    .disabled(isSending || displayName.isEmpty || username.isEmpty || password.count < 6)
                    .opacity((isSending || displayName.isEmpty || username.isEmpty || password.count < 6) ? 0.6 : 1)

                    if let error = viewModel.errorMessage, !error.isEmpty {
                        Text(error)
                            .font(Font.Vedad.caption2)
                            .foregroundColor(.error)
                            .padding(.top, VedadSpacing.sm)
                    }
                }
                .padding()
            }
            .glassCard(cornerRadius: VedadRadius.xl)
            .padding(.horizontal, VedadSpacing.lg)
        }
        .appBackground()
    }
}
