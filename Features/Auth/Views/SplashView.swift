//
//  SplashView.swift
//  VedadTeamApp
//

import SwiftUI

struct SplashView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var pulse = false
    @State private var ringRotation: Double = 0
    @State private var orbitAngle: Double = 0
    @State private var revealLogo = false

    var body: some View {
        ZStack {
            LiquidGlassBackdrop()

            VStack(spacing: 26) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.cyan.opacity(0.45), Color.blue.opacity(0.08), .clear],
                                center: .center,
                                startRadius: 12,
                                endRadius: 125
                            )
                        )
                        .frame(width: 240, height: 240)
                        .scaleEffect(pulse ? 1.12 : 0.92)

                    Circle()
                        .trim(from: 0.08, to: 0.78)
                        .stroke(
                            AngularGradient(
                                colors: [.cyan, .blue, .purple.opacity(0.7), .cyan],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                        )
                        .frame(width: 138, height: 138)
                        .rotationEffect(.degrees(ringRotation))

                    Circle()
                        .fill(Color.white)
                        .frame(width: 9, height: 9)
                        .shadow(color: .cyan, radius: 10)
                        .offset(x: 69)
                        .rotationEffect(.degrees(orbitAngle))

                    ZStack {
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 30, style: .continuous)
                                    .stroke(
                                        LinearGradient(
                                            colors: [.white.opacity(0.55), .cyan.opacity(0.25), .clear],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                            .frame(width: 104, height: 104)
                            .shadow(color: .cyan.opacity(0.3), radius: 24, y: 10)

                        Image(systemName: "sparkles")
                            .font(.system(size: 42, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(colors: [.white, .cyan], startPoint: .top, endPoint: .bottom)
                            )
                            .scaleEffect(revealLogo ? 1 : 0.6)
                    }
                }

                VStack(spacing: 8) {
                    Text("VEDAD TEAM")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .tracking(2.5)
                        .foregroundColor(.white)

                    Text("Liquid Glass Workspace")
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(.cyan.opacity(0.9))
                }
                .opacity(revealLogo ? 1 : 0)
                .offset(y: revealLogo ? 0 : 12)

                Capsule()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 160, height: 5)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.clear, .cyan, .white, .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: 70, height: 5)
                            .offset(x: pulse ? 95 : -70)
                    }
                    .clipShape(Capsule())
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                revealLogo = true
            }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = true
            }
            withAnimation(.linear(duration: 2.8).repeatForever(autoreverses: false)) {
                ringRotation = 360
            }
            withAnimation(.linear(duration: 3.6).repeatForever(autoreverses: false)) {
                orbitAngle = 360
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                viewModel.restoreSession()
            }
        }
    }
}
