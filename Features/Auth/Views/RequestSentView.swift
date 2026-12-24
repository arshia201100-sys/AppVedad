//
//  RequestSentView.swift
//  VedadTeamApp
//

import SwiftUI

struct RequestSentView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var checked = false

    var body: some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            VStack(spacing: VedadSpacing.lg) {
                ZStack {
                    RoundedRectangle(cornerRadius: VedadRadius.lg)
                        .fill(Color.success.opacity(0.15))
                        .frame(width: 100, height: 100)

                    Image(systemName: checked ? "checkmark.circle.fill" : "paperplane.fill")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.success)
                        .scaleEffect(checked ? 1.1 : 1.0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.6), value: checked)
                }
                .onAppear { checked = true }

                Text(L10n.requestSent)
                    .font(Font.Vedad.title3)

                Text(L10n.requestSentDescription)
                    .font(Font.Vedad.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, VedadSpacing.lg)

                Spacer().frame(height: VedadSpacing.xl)

                GlassButton(title: L10n.goToLobby, icon: "arrow.right.circle.fill") {
                    withAnimation { viewModel.screen = .lobby }
                }
            }
            .padding()
            .glassCard(cornerRadius: VedadRadius.xl)
            .padding(.horizontal, VedadSpacing.lg)
        }
        .appBackground()
    }
}
