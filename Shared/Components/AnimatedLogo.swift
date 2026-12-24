//
//  AnimatedLogo.swift
//  VedadTeamApp
//

import SwiftUI

struct AnimatedLogo: View {
    @State private var scale: CGFloat = 0.45
    @State private var opacity: Double = 0
    @State private var pulse: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: VedadRadius.xl)
                .fill(LinearGradient(colors: [Color.brandPrimary, Color.brandPrimaryDark], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 120, height: 120)
                .shadow(color: Color.brandPrimary.opacity(0.45), radius: pulse ? 20 : 10, x: 0, y: pulse ? 12 : 6)

            Text("D")
                .font(.system(size: 56, weight: .black, design: .rounded))
                .foregroundColor(.white)
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
