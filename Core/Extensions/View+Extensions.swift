//
//  View+Extensions.swift
//  VedadTeamApp
//

import SwiftUI

extension View {
    /// Sheshayi / glassmorphism card (Telegram-like)
    func glassCard(cornerRadius: CGFloat = VedadRadius.md) -> some View {
        self
            .padding(VedadSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.surface)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
            )
    }

    func appBackground() -> some View {
        self.background(
            LinearGradient(
                colors: [Color.elevatedSurface, Color.secondaryBackground.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }

    func hSpacing() -> some View {
        self.frame(maxWidth: .infinity, alignment: .leading)
    }

    func centered() -> some View {
        self.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
