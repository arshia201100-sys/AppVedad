//
//  GlassButton.swift
//  VedadTeamApp
//

import SwiftUI

struct GlassButton: View {
    let title: String
    let icon: String?
    var action: () -> Void
    var isPrimary: Bool = true

    var body: some View {
        Button(action: action) {
            HStack(spacing: VedadSpacing.md) {
                if let icon = icon { Image(systemName: icon) }
                Text(title)
                    .font(Font.Vedad.subheadline)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: isPrimary ? .infinity : nil)
            .padding(.vertical, VedadSpacing.md)
            .foregroundColor(isPrimary ? .white : .primary)
            .background(
                RoundedRectangle(cornerRadius: VedadRadius.lg)
                    .fill(isPrimary ? Color.brandPrimary : Color.secondaryBackground)
                    .shadow(color: Color.black.opacity(isPrimary ? 0.15 : 0.05), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .glassCard(cornerRadius: VedadRadius.lg)
    }
}
