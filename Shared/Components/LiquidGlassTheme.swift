//
//  LiquidGlassTheme.swift
//  VedadTeamApp
//

import SwiftUI

enum GlassSurfaceKind {
    case regular
    case clear
    case interactive
}

struct LiquidGlassBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.05, blue: 0.11),
                    Color(red: 0.07, green: 0.11, blue: 0.22),
                    Color(red: 0.03, green: 0.04, blue: 0.09)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.20))
                .frame(width: 300, height: 300)
                .blur(radius: 95)
                .offset(x: -120, y: -230)
                .allowsHitTesting(false)

            Circle()
                .fill(Color.indigo.opacity(0.28))
                .frame(width: 340, height: 340)
                .blur(radius: 110)
                .offset(x: 135, y: 210)
                .allowsHitTesting(false)
        }
    }
}

struct LiquidGlassCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    let kind: GlassSurfaceKind
    let tint: Color

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .background {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(tint.opacity(0.08))
                        .glassEffect(glassStyle, in: .rect(cornerRadius: cornerRadius))
                }
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.22), lineWidth: 0.8)
                        .allowsHitTesting(false)
                )
        } else {
            content
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(tint.opacity(0.10))
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.32), .white.opacity(0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                )
        }
    }

    @available(iOS 26.0, *)
    private var glassStyle: Glass {
        switch kind {
        case .regular:
            return .regular.tint(tint.opacity(0.22))
        case .clear:
            return .clear.tint(tint.opacity(0.16))
        case .interactive:
            return .regular.tint(tint.opacity(0.28)).interactive()
        }
    }
}

extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 20,
        kind: GlassSurfaceKind = .regular,
        tint: Color = .cyan
    ) -> some View {
        modifier(LiquidGlassCardModifier(cornerRadius: cornerRadius, kind: kind, tint: tint))
    }
}
