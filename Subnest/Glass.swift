import SwiftUI

// MARK: - 液态玻璃（iOS 26 原生 glassEffect，低版本 Material 回退）

/// 原生液态玻璃：iOS 26 用系统 glassEffect（regular，可选 tint / interactive），
/// iOS 17–25 回退 Material + 高光描边的自绘玻璃。
/// glassEffect 之外再叠一层细高光描边（overlay，上亮下淡）+ 柔和投影：
/// 纯色/纯黑背景上玻璃折射不明显，靠边缘光与悬浮阴影模拟原生底栏的观感。
/// 描边只走 overlay、投影加在容器层，绝不在 glassEffect 下面垫实色背景。
struct NativeGlassModifier<S: Shape>: ViewModifier {
    var shape: S
    var interactive: Bool = false
    var tint: Color? = nil
    var shadowOpacity: Double = 0.14
    var shadowRadius: CGFloat = 14
    var shadowY: CGFloat = 6

    @Environment(\.colorScheme) private var colorScheme

    /// 边缘高光渐变：深色模式上沿 0.35 → 下沿 0.08，浅色模式适当降低存在感；
    /// tint 玻璃（如黑色选择卡片 pill）描边再弱一档，避免抢眼。
    private var edgeGradient: LinearGradient {
        let top: Double
        let bottom: Double
        if tint != nil {
            top = colorScheme == .dark ? 0.20 : 0.30
            bottom = 0.04
        } else if colorScheme == .dark {
            top = 0.35
            bottom = 0.08
        } else {
            top = 0.60
            bottom = 0.12
        }
        return LinearGradient(
            colors: [Color.white.opacity(top), Color.white.opacity(bottom)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            glassContent(content)
                .overlay(
                    shape
                        .stroke(edgeGradient, lineWidth: 1)
                        .allowsHitTesting(false)
                )
                .shadow(color: Color.black.opacity(shadowOpacity),
                        radius: shadowRadius, x: 0, y: shadowY)
        } else if let tintColor = tint {
            content
                .background(
                    shape
                        .fill(tintColor)
                        .shadow(color: Color.black.opacity(shadowOpacity),
                                radius: shadowRadius, x: 0, y: shadowY)
                )
                .overlay(
                    shape
                        .stroke(edgeGradient, lineWidth: 1)
                        .allowsHitTesting(false)
                )
        } else {
            // Material 回退自带高光描边，只透传投影参数，不重复描边
            content.glassBackground(shape, shadowOpacity: shadowOpacity,
                                    shadowRadius: shadowRadius, shadowY: shadowY)
        }
    }

    @available(iOS 26.0, *)
    @ViewBuilder
    private func glassContent(_ content: Content) -> some View {
        switch (interactive, tint) {
        case (true, .some(let tintColor)):
            content.glassEffect(.regular.tint(tintColor).interactive(), in: shape)
        case (true, .none):
            content.glassEffect(.regular.interactive(), in: shape)
        case (false, .some(let tintColor)):
            content.glassEffect(.regular.tint(tintColor), in: shape)
        case (false, .none):
            content.glassEffect(.regular, in: shape)
        }
    }
}

extension View {
    func nativeGlass<S: Shape>(in shape: S, interactive: Bool = false, tint: Color? = nil,
                               shadowOpacity: Double = 0.14, shadowRadius: CGFloat = 14,
                               shadowY: CGFloat = 6) -> some View {
        modifier(NativeGlassModifier(shape: shape, interactive: interactive, tint: tint,
                                     shadowOpacity: shadowOpacity, shadowRadius: shadowRadius,
                                     shadowY: shadowY))
    }
}

/// 玻璃容器：iOS 26 用 GlassEffectContainer 包裹一组玻璃元素，
/// 让相邻玻璃正确融合/折射；低版本原样透传。
/// 注意：glassEffect 必须直接作用在内容上，容器与内容都不能有不透明背景垫底，
/// 否则玻璃效果会被垫底填充吃掉（只剩一块实色）。
struct GlassContainerModifier: ViewModifier {
    var spacing: CGFloat = 12

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content
            }
        } else {
            content
        }
    }
}

extension View {
    func glassContainer(spacing: CGFloat = 12) -> some View {
        modifier(GlassContainerModifier(spacing: spacing))
    }
}

/// Material 自绘玻璃背景（iOS 26 以下的回退样式）
struct GlassBackgroundModifier<S: Shape>: ViewModifier {
    var shape: S
    var shadowOpacity: Double = 0.14
    var shadowRadius: CGFloat = 16
    var shadowY: CGFloat = 6

    func body(content: Content) -> some View {
        content
            .background(
                shape
                    .fill(.ultraThinMaterial)
                    .shadow(color: Color.black.opacity(shadowOpacity),
                            radius: shadowRadius, x: 0, y: shadowY)
            )
            .overlay(
                shape.stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.white.opacity(0.10)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
            )
    }
}

extension View {
    func glassBackground<S: Shape>(_ shape: S, shadowOpacity: Double = 0.14,
                                   shadowRadius: CGFloat = 16, shadowY: CGFloat = 6) -> some View {
        modifier(GlassBackgroundModifier(shape: shape, shadowOpacity: shadowOpacity,
                                         shadowRadius: shadowRadius, shadowY: shadowY))
    }
}
