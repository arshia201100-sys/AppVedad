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
        ZStack {
            if isDark {
                LinearGradient(
                    colors: [
                        Color(red: 0.08, green: 0.12, blue: 0.17),
                        Color(red: 0.10, green: 0.15, blue: 0.21)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.94, green: 0.95, blue: 0.97),
                        Color(red: 0.96, green: 0.97, blue: 0.98)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
    }
}

struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 16
    var kind: GlassSurfaceKind = .regular
    var tint: Color = Color(red: 0.00, green: 0.53, blue: 0.80)
    var isDark: Bool = true

    func body(content: Content) -> some View {
        let baseFill: Color = {
            if isDark {
                switch kind {
                case .clear: return Color(red: 0.13, green: 0.18, blue: 0.24).opacity(0.65)
                case .regular: return Color(red: 0.13, green: 0.18, blue: 0.24)
                case .interactive: return Color(red: 0.17, green: 0.23, blue: 0.30)
                }
            } else {
                switch kind {
                case .clear: return Color.white.opacity(0.75)
                case .regular: return Color.white
                case .interactive: return Color(red: 0.92, green: 0.95, blue: 0.98)
                }
            }
        }()

        let strokeColor: Color = isDark
            ? Color.white.opacity(kind == .interactive ? 0.14 : 0.07)
            : Color.black.opacity(kind == .interactive ? 0.12 : 0.07)

        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(baseFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(strokeColor, lineWidth: 1)
                    )
            )
    }
}

extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 16,
        kind: GlassSurfaceKind = .regular,
        tint: Color = Color(red: 0.00, green: 0.53, blue: 0.80),
        isDark: Bool = true
    ) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius, kind: kind, tint: tint, isDark: isDark))
    }
}
