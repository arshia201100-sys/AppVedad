//
//  PremiumBadge.swift
//  VedadTeamApp
//

import SwiftUI

struct PremiumBadge: View {
    var body: some View {
        HStack(spacing: VedadSpacing.xs) {
            Image(systemName: "star.fill")
            Text(L10n.premium)
                .fontWeight(.bold)
        }
        .font(Font.Vedad.caption2)
        .padding(.horizontal, VedadSpacing.sm)
        .padding(.vertical, VedadSpacing.xs)
        .background(Capsule().fill(Color.premiumGold.opacity(0.18)))
        .foregroundColor(Color.premiumGold)
        .overlay(Capsule().stroke(Color.premiumGold.opacity(0.5), lineWidth: 1))
    }
}
