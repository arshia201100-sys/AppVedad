//
//  SplashView.swift
//  VedadTeamApp
//

import SwiftUI

struct SplashView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    var body: some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            VStack(spacing: VedadSpacing.lg) {
                AnimatedLogo()

                Text(L10n.daxx)
                    .font(Font.Vedad.title1)
                    .foregroundColor(.primary)

                Text(L10n.teamVedad)
                    .font(Font.Vedad.subheadline)
                    .foregroundColor(.secondary)

                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Color.brandPrimary))
                    .scaleEffect(0.9)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                withAnimation(.easeInOut(duration: 0.4)) {
                    viewModel.screen = viewModel.isLoggedIn ? .lobby : .teamCodeLogin
                }
            }
        }
    }
}
