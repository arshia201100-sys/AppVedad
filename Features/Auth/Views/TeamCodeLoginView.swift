//
//  TeamCodeLoginView.swift
//  VedadTeamApp
//

import SwiftUI
import UIKit

struct TeamCodeLoginView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var code: String = ""
    @State private var isChecking = false
    @State private var wrong = false

    var body: some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            VStack(spacing: VedadSpacing.lg) {
                Text(L10n.enterTeamCode)
                    .font(Font.Vedad.title2)
                    .foregroundColor(.primary)

                Text(L10n.getInviteCodeFromOwner)
                    .font(Font.Vedad.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                TextField(L10n.inviteCodePlaceholder, text: $code)
                    .textInputAutocapitalization(.characters)
                    .disableAutocorrection(true)
                    .padding()
                    .background(Color.secondaryBackground)
                    .cornerRadius(VedadRadius.md)
                    .overlay(RoundedRectangle(cornerRadius: VedadRadius.md).stroke(Color.separator, lineWidth: 1))
                    .padding(.horizontal, VedadSpacing.lg)

                if wrong || viewModel.errorMessage != nil {
                    Text(viewModel.errorMessage ?? L10n.invalidCode)
                        .font(Font.Vedad.caption2)
                        .foregroundColor(.error)
                        .multilineTextAlignment(.center)
                }

                GlassButton(title: L10n.verifyCodeButton, icon: "checkmark.circle.fill") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    let normalized = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
                    isChecking = true
                    Task {
                        let ok = await viewModel.validateTeamCode(normalized)
                        isChecking = false
                        if ok {
                            wrong = false
                            viewModel.setTeam(by: normalized)
                            withAnimation { viewModel.screen = .profileSetup }
                        } else {
                            wrong = true
                        }
                    }
                }
                .disabled(isChecking || code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity((isChecking || code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) ? 0.6 : 1)

                if isChecking {
                    ProgressView()
                }
            }
            .padding()
            .glassCard(cornerRadius: VedadRadius.xl)
            .padding(.horizontal, VedadSpacing.lg)
        }
        .appBackground()
    }
}
