//
//  LiquidGlassTheme.swift
//  VedadTeamApp
//

import SwiftUI

enum GlassSurfaceKind {
    case clear
    case regular
    case interactive
}

struct LiquidGlassBackdrop: View {
    var isDark: Bool = true

    var body: some View {
        Group {
            if isDark {
                Color(red: 0.04, green: 0.04, blue: 0.05)
            } else {
                Color(red: 0.96, green: 0.96, blue: 0.97)
            }
        }
        .ignoresSafeArea()
    }
}

struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 18
    var kind: GlassSurfaceKind = .regular
    var tint: Color = .primary
    var isDark: Bool = true

    func body(content: Content) -> some View {
        let fillColor: Color = {
            if isDark {
                switch kind {
                case .clear: return Color.white.opacity(0.05)
                case .regular: return Color.white.opacity(0.08)
                case .interactive: return Color.white.opacity(0.13)
                }
            } else {
                switch kind {
                case .clear: return Color.white.opacity(0.65)
                case .regular: return Color.white.opacity(0.92)
                case .interactive: return Color.black.opacity(0.05)
                }
            }
        }()

        let borderColor: Color = isDark
            ? Color.white.opacity(kind == .interactive ? 0.22 : 0.12)
            : Color.black.opacity(kind == .interactive ? 0.16 : 0.08)

        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(fillColor)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(borderColor, lineWidth: 0.8)
                    )
            )
    }
}

extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 18,
        kind: GlassSurfaceKind = .regular,
        tint: Color = .primary,
        isDark: Bool = true
    ) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius, kind: kind, tint: tint, isDark: isDark))
    }
}
