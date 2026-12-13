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

// MARK: - 卡片样式

struct CardStyleModifier: ViewModifier {
    @AppStorage("cornerStyle") private var cornerStyle: String = "round"
    @AppStorage("glassCards") private var glassCards: Bool = false
    var padding: CGFloat = Design.cardPadding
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
    func cardStyle(padding: CGFloat = Design.cardPadding, cornerRadius: CGFloat? = nil) -> some View {
        modifier(CardStyleModifier(padding: padding, cornerRadius: cornerRadius))
    }

    /// List 行的统一外观：透明底、无分隔线
    func plainRow() -> some View {
        self
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 6, leading: Design.pagePadding, bottom: 6, trailing: Design.pagePadding))
    }
}

// MARK: - 通用组件

struct IconBadge: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    var symbol: String
    var colorName: String = "theme"
    var size: CGFloat = Design.iconBadgeSize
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
