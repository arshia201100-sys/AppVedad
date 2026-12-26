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
                Color.black
                RadialGradient(
                    colors: [Color.white.opacity(0.14), Color.clear],
                    center: .topLeading,
                    startRadius: 20,
                    endRadius: 420
                )
                RadialGradient(
                    colors: [Color.white.opacity(0.08), Color.clear],
                    center: .bottomTrailing,
                    startRadius: 40,
                    endRadius: 380
                )
            } else {
                Color(red: 0.95, green: 0.95, blue: 0.97)
                RadialGradient(
                    colors: [Color.black.opacity(0.08), Color.clear],
                    center: .topLeading,
                    startRadius: 20,
                    endRadius: 420
                )
                RadialGradient(
                    colors: [Color.black.opacity(0.05), Color.clear],
                    center: .bottomTrailing,
                    startRadius: 40,
                    endRadius: 380
                )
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

    @ViewBuilder
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        if #available(iOS 26.0, *) {
            switch kind {
            case .clear:
                content.glassEffect(.clear, in: shape)
            case .regular:
                content.glassEffect(.regular, in: shape)
            case .interactive:
                content.glassEffect(.regular.interactive(), in: shape)
            }
        } else {
            let fillColor: Color = isDark
                ? Color.white.opacity(kind == .interactive ? 0.12 : 0.07)
                : Color.white.opacity(kind == .interactive ? 0.90 : 0.72)

            let borderColor: Color = isDark
                ? Color.white.opacity(kind == .interactive ? 0.24 : 0.12)
                : Color.black.opacity(kind == .interactive ? 0.16 : 0.08)

            content
                .background(
                    shape
                        .fill(.ultraThinMaterial)
                        .overlay(shape.fill(fillColor))
                        .overlay(shape.stroke(borderColor, lineWidth: 0.8))
                )
        }
    }
}

/// برای گروه‌بندی کنترل‌های شیشه‌ای کنار هم تا در iOS 26 مثل مایع با هم ادغام شن
struct NativeGlassContainer<Content: View>: View {
    var spacing: CGFloat = 10
    @ViewBuilder var content: () -> Content

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content()
            }
        } else {
            content()
        }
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

    @ViewBuilder
    func nativeGlassButton(prominent: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
            } else {
                self.buttonStyle(.glass)
            }
        } else {
            self.buttonStyle(.plain)
        }
    }
}
