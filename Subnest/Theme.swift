import SwiftUI

// MARK: - 设计令牌（全 App 统一间距 / 圆角 / 尺寸，改一处全生效）

enum Design {
    /// 页面水平边距
    static let pagePadding: CGFloat = 16
    /// 卡片内边距
    static let cardPadding: CGFloat = 18
    /// 卡片/区块纵向间距
    static let sectionSpacing: CGFloat = 16
    /// 列表行内元素间距
    static let rowSpacing: CGFloat = 12
    /// Dock 统一高度（与原生底栏对齐，五种样式一致）
    static let dockHeight: CGFloat = 64
    /// Dock 滚动收窄高度
    static let dockCompactHeight: CGFloat = 52
    /// 自绘 Dock 时内容底部预留
    static let dockContentInset: CGFloat = 78
    /// 图标徽章默认尺寸
    static let iconBadgeSize: CGFloat = 48
}

// MARK: - 个性化：主题色

/// 主题色，存 @AppStorage("themeColor")
enum AppTheme: String, CaseIterable, Identifiable {
    case purple
    case blue
    case green
    case orange
    case pink
    case graphite

    var id: String { rawValue }

    var label: String {
        switch self {
        case .purple: return "紫"
        case .blue: return "蓝"
        case .green: return "绿"
        case .orange: return "橙"
        case .pink: return "粉"
        case .graphite: return "石墨黑"
        }
    }

    var color: Color {
        switch self {
        case .purple: return Color(red: 0.48, green: 0.36, blue: 0.99)
        case .blue: return Color(red: 0.10, green: 0.45, blue: 0.95)
        case .green: return Color(red: 0.05, green: 0.65, blue: 0.45)
        case .orange: return Color(red: 0.96, green: 0.52, blue: 0.10)
        case .pink: return Color(red: 0.93, green: 0.35, blue: 0.55)
        case .graphite: return Color(red: 0.16, green: 0.16, blue: 0.18)
        }
    }

    /// 账单头图等处用的渐变（深 → 浅）
    var gradientColors: [Color] {
        switch self {
        case .purple:
            return [Color(red: 0.42, green: 0.28, blue: 0.85),
                    Color(red: 0.62, green: 0.52, blue: 0.95),
                    Color(red: 0.85, green: 0.80, blue: 0.98)]
        case .blue:
            return [Color(red: 0.05, green: 0.32, blue: 0.80),
                    Color(red: 0.15, green: 0.55, blue: 0.95),
                    Color(red: 0.70, green: 0.85, blue: 0.99)]
        case .green:
            return [Color(red: 0.02, green: 0.50, blue: 0.38),
                    Color(red: 0.10, green: 0.72, blue: 0.52),
                    Color(red: 0.72, green: 0.93, blue: 0.82)]
        case .orange:
            return [Color(red: 0.85, green: 0.38, blue: 0.05),
                    Color(red: 0.97, green: 0.58, blue: 0.15),
                    Color(red: 0.99, green: 0.86, blue: 0.68)]
        case .pink:
            return [Color(red: 0.80, green: 0.22, blue: 0.45),
                    Color(red: 0.94, green: 0.42, blue: 0.60),
                    Color(red: 0.99, green: 0.82, blue: 0.88)]
        case .graphite:
            return [Color(red: 0.10, green: 0.10, blue: 0.12),
                    Color(red: 0.28, green: 0.28, blue: 0.32),
                    Color(red: 0.72, green: 0.72, blue: 0.76)]
        }
    }

    static func from(_ raw: String) -> AppTheme {
        AppTheme(rawValue: raw) ?? .purple
    }
}

// MARK: - 个性化：背景风格

/// 页面背景风格，存 @AppStorage("backgroundStyle")
enum BackgroundStyle: String, CaseIterable, Identifiable {
    case gray
    case white
    case warm
    case deep

    var id: String { rawValue }

    var label: String {
        switch self {
        case .gray: return "浅灰"
        case .white: return "纯白"
        case .warm: return "暖米"
        case .deep: return "深邃"
        }
    }

    /// 深邃在浅色模式下强制内容区用深色配色，保证文字可读
    var forcesDarkContent: Bool { self == .deep }

    func pageColor(scheme: ColorScheme) -> Color {
        if scheme == .dark {
            switch self {
            case .gray: return Color(.systemGroupedBackground)
            case .white: return Color(red: 0.13, green: 0.13, blue: 0.15)
            case .warm: return Color(red: 0.16, green: 0.14, blue: 0.11)
            case .deep: return Color(red: 0.04, green: 0.04, blue: 0.06)
            }
        }
        switch self {
        case .gray: return Color(.systemGroupedBackground)
        case .white: return .white
        case .warm: return Color(red: 0.98, green: 0.955, blue: 0.905)
        case .deep: return Color(red: 0.07, green: 0.07, blue: 0.10)
        }
    }

    static func from(_ raw: String) -> BackgroundStyle {
        BackgroundStyle(rawValue: raw) ?? .gray
    }
}

/// 统一页面背景：读取 backgroundStyle 并应用；深邃时把内容区切到深色配色。
/// 叠一层极淡的主题色光晕缓慢呼吸流动，让背景有生命感但不刺眼；
/// 动效关闭时静止。
struct PageBackgroundModifier: ViewModifier {
    @AppStorage("backgroundStyle") private var backgroundStyle: String = "gray"
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true
    @Environment(\.colorScheme) private var colorScheme
    @State private var breathing = false

    func body(content: Content) -> some View {
        let style = BackgroundStyle.from(backgroundStyle)
        let effectiveScheme: ColorScheme = style.forcesDarkContent ? .dark : colorScheme
        let glow = AppTheme.from(themeColor).color
        return content
            .environment(\.colorScheme, effectiveScheme)
            .background(
                ZStack {
                    style.pageColor(scheme: effectiveScheme)
                    RadialGradient(
                        colors: [glow.opacity(effectiveScheme == .dark ? 0.10 : 0.06), .clear],
                        center: breathing ? UnitPoint(x: 0.85, y: 0.05) : UnitPoint(x: 0.15, y: 0.05),
                        startRadius: 0,
                        endRadius: 420
                    )
                    RadialGradient(
                        colors: [glow.opacity(effectiveScheme == .dark ? 0.06 : 0.04), .clear],
                        center: breathing ? UnitPoint(x: 0.1, y: 0.95) : UnitPoint(x: 0.9, y: 0.95),
                        startRadius: 0,
                        endRadius: 380
                    )
                }
                .ignoresSafeArea()
                .onAppear {
                    guard animationsEnabled, !breathing else { return }
                    withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                        breathing = true
                    }
                }
            )
    }
}

extension View {
    func pageBackground() -> some View {
        modifier(PageBackgroundModifier())
    }
}

// MARK: - 个性化：卡片圆角

/// 卡片圆角档位，存 @AppStorage("cornerStyle")
enum CornerStyle: String, CaseIterable, Identifiable {
    case round
    case standard
    case sharp

    var id: String { rawValue }

    var label: String {
        switch self {
        case .round: return "圆润"
        case .standard: return "标准"
        case .sharp: return "利落"
        }
    }

    var radius: CGFloat {
        switch self {
        case .round: return 28
        case .standard: return 20
        case .sharp: return 12
        }
    }

    static func from(_ raw: String) -> CornerStyle {
        CornerStyle(rawValue: raw) ?? .round
    }
}

// MARK: - 颜色

enum Palette {
    /// 订阅可选颜色；"theme" 表示跟随主题色
    static let colorNames = ["theme", "blue", "purple", "orange", "green", "pink", "red", "teal", "indigo", "gray", "black"]

    static func color(_ name: String) -> Color {
        switch name {
        case "purple": return .purple
        case "orange": return .orange
        case "green": return .green
        case "pink": return .pink
        case "red": return .red
        case "teal": return .teal
        case "indigo": return .indigo
        case "gray": return .gray
        case "black": return .primary
        case "theme": return AppTheme.purple.color
        default: return .blue
        }
    }

    static var cardBackground: Color { Color(.secondarySystemGroupedBackground) }
    static var flowOrange: Color { .orange }
}
