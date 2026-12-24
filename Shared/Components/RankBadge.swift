//
//  RankBadge.swift
//  VedadTeamApp
//

import SwiftUI

struct RankBadge: View {
    let rank: String?
    let colorHex: String?

    var body: some View {
        if let rank = rank, !rank.isEmpty {
            Text(rank)
                .font(Font.Vedad.caption2)
                .fontWeight(.bold)
                .padding(.horizontal, VedadSpacing.sm)
                .padding(.vertical, VedadSpacing.xs)
                .background(
                    Capsule()
                        .fill((Color(hex: colorHex ?? "9ca3af")).opacity(0.18))
                )
                .foregroundColor(Color(hex: colorHex ?? "9ca3af"))
                .overlay(
                    Capsule().stroke(Color(hex: colorHex ?? "9ca3af").opacity(0.5), lineWidth: 1)
                )
        }
    }
}
