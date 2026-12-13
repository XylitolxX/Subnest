import SwiftUI
import UIKit

// MARK: - 格式化

enum Format {
    static func money(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        let number = formatter.string(from: NSNumber(value: abs(value))) ?? "0.00"
        return (value < 0 ? "-¥" : "¥") + number
    }

    static func money(_ value: Double, hidden: Bool) -> String {
        hidden ? "¥••••" : money(value)
    }

    /// 按币种符号显示（订阅多币种用）；JPY/KRW 等大面额币种不显示小数
    static func money(_ value: Double, currency: String) -> String {
        let info = Currency.from(currency)
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let noFraction = (info == .jpy || info == .krw) && value == value.rounded()
        formatter.minimumFractionDigits = noFraction ? 0 : 2
        formatter.maximumFractionDigits = noFraction ? 0 : 2
        let number = formatter.string(from: NSNumber(value: abs(value))) ?? "0.00"
        return (value < 0 ? "-" : "") + info.symbol + number
    }

    static func money(_ value: Double, currency: String, hidden: Bool) -> String {
        hidden ? Currency.from(currency).symbol + "••••" : money(value, currency: currency)
    }

    static func date(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }

    static func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: date)
    }

    static func monthTitle(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: date)
    }

    static func monthShort(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月"
        return formatter.string(from: date)
    }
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

/// 统一页面背景：读取 backgroundStyle 并应用；深邃时把内容区切到深色配色
struct PageBackgroundModifier: ViewModifier {
    @AppStorage("backgroundStyle") private var backgroundStyle: String = "gray"
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let style = BackgroundStyle.from(backgroundStyle)
        let effectiveScheme: ColorScheme = style.forcesDarkContent ? .dark : colorScheme
        return content
            .environment(\.colorScheme, effectiveScheme)
            .background(style.pageColor(scheme: effectiveScheme).ignoresSafeArea())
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

// MARK: - 卡片样式

struct CardStyleModifier: ViewModifier {
    @AppStorage("cornerStyle") private var cornerStyle: String = "round"
    @AppStorage("glassCards") private var glassCards: Bool = false
    var padding: CGFloat = 18
    /// 显式指定圆角时忽略档位设置
    var cornerRadius: CGFloat? = nil

    func body(content: Content) -> some View {
        let radius = cornerRadius ?? CornerStyle.from(cornerStyle).radius
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let padded = content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
        return Group {
            if glassCards {
                // iOS 26 原生液态玻璃卡片，低版本 Material 回退
                padded.nativeGlass(in: shape)
            } else {
                padded.background(
                    shape
                        .fill(Palette.cardBackground)
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
                )
            }
        }
    }
}

extension View {
    func cardStyle(padding: CGFloat = 18, cornerRadius: CGFloat? = nil) -> some View {
        modifier(CardStyleModifier(padding: padding, cornerRadius: cornerRadius))
    }

    /// List 行的统一外观：透明底、无分隔线
    func plainRow() -> some View {
        self
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
    }
}

// MARK: - 通用组件

struct IconBadge: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    var symbol: String
    var colorName: String = "theme"
    var size: CGFloat = 48
    /// 服务库原 App 图标文件名（svc-xxx），非空且图片存在时优先显示原图标
    var iconImage: String = ""

    private var resolvedColor: Color {
        colorName == "theme" ? AppTheme.from(themeColor).color : Palette.color(colorName)
    }

    var body: some View {
        Group {
            if !iconImage.isEmpty, let uiImage = UIImage(named: iconImage) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.27, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                        .fill(resolvedColor.opacity(0.14))
                    Image(systemName: symbol)
                        .font(.system(size: size * 0.42, weight: .semibold))
                        .foregroundColor(resolvedColor)
                }
                .frame(width: size, height: size)
            }
        }
    }
}

struct CircleButton: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    var systemName: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(AppTheme.from(themeColor).color)
                .frame(width: 48, height: 48)
                .nativeGlass(in: Circle(), interactive: true)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

/// 主题色胶囊按钮
struct ThemeCapsuleButton: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    var title: String
    var systemName: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemName = systemName {
                    Image(systemName: systemName)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Capsule().fill(AppTheme.from(themeColor).color))
        }
        .buttonStyle(PressableButtonStyle())
    }
}

/// 用户头像文件（Documents/avatar.jpg）；保存/移除后递增 @AppStorage("avatarVersion") 触发各处刷新
enum AvatarStore {
    static var fileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return docs.appendingPathComponent("avatar.jpg")
    }

    static func load() -> UIImage? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    static func save(_ image: UIImage) {
        if let data = image.jpegData(compressionQuality: 0.85) {
            try? data.write(to: fileURL, options: [.atomic])
        }
    }

    static func remove() {
        try? FileManager.default.removeItem(at: fileURL)
    }

    /// 中心裁成方形并缩到最长边 512（先按方向重绘，避免 EXIF 旋转导致裁偏）
    static func squared(_ image: UIImage, maxSide: CGFloat = 512) -> UIImage {
        let side = min(image.size.width, image.size.height)
        let target = min(side, maxSide)
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: target, height: target))
        return renderer.image { _ in
            let scale = target / side
            let drawSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let origin = CGPoint(x: (target - drawSize.width) / 2, y: (target - drawSize.height) / 2)
            image.draw(in: CGRect(origin: origin, size: drawSize))
        }
    }
}

struct AvatarCircle: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("avatarVersion") private var avatarVersion: Int = 0
    var size: CGFloat = 56
    @State private var bounceScale: CGFloat = 1

    var body: some View {
        Group {
            if let image = AvatarStore.load() {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Circle().fill(AppTheme.from(themeColor).color.opacity(0.16))
                    Image(systemName: "person.fill")
                        .font(.system(size: size * 0.5))
                        .foregroundColor(AppTheme.from(themeColor).color)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .scaleEffect(bounceScale)
        .id(avatarVersion)
        .onChange(of: avatarVersion) { _, _ in
            // 更换/移除头像后轻微弹跳一下
            guard Motion.enabled else { return }
            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                bounceScale = 0.85
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55).delay(0.12)) {
                bounceScale = 1
            }
        }
    }
}

struct EmptyCard: View {
    var title: String
    var subtitle: String
    var symbol: String = "plus"

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(.systemGray5))
                Image(systemName: symbol)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .frame(width: 60, height: 60)
            .breathing()

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.title3)
                    .fontWeight(.bold)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .cardStyle(padding: 20, cornerRadius: 32)
    }
}

struct MonthSwitcher: View {
    @Binding var month: Date
    var titleFont: Font = .title2

    var body: some View {
        HStack(spacing: 6) {
            Button(action: { month = DateUtil.addMonths(-1, to: month) }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(PressableButtonStyle(scale: 0.85))

            Text(Format.monthTitle(month))
                .font(titleFont)
                .fontWeight(.bold)
                .contentTransition(.numericText())
                .animation(Motion.enabled ? Motion.snappy : nil, value: month)

            Button(action: { month = DateUtil.addMonths(1, to: month) }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(PressableButtonStyle(scale: 0.85))
        }
    }
}

/// 金额输入解析
func parseAmount(_ text: String) -> Double {
    let cleaned = text.trimmingCharacters(in: .whitespaces)
    return Double(cleaned) ?? 0
}

func amountString(_ value: Double) -> String {
    if value == 0 { return "" }
    if value == value.rounded() {
        return String(format: "%.0f", value)
    }
    return String(format: "%.2f", value)
}
