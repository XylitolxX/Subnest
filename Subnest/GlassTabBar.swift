import SwiftUI

// MARK: - 底栏样式

/// 悬浮底栏样式，存 @AppStorage("tabBarStyle")，默认分体玻璃
enum TabBarStyle: String, CaseIterable, Identifiable {
    case original
    case split
    case rail
    case capsule
    case dual

    var id: String { rawValue }

    var label: String {
        switch self {
        case .original: return "原有样式"
        case .split: return "分体玻璃"
        case .rail: return "线轨玻璃"
        case .capsule: return "单胶囊玻璃"
        case .dual: return "双岛玻璃"
        }
    }

    static func from(_ raw: String) -> TabBarStyle {
        TabBarStyle(rawValue: raw) ?? .split
    }
}

struct TabBarItem: Identifiable {
    var tag: Int
    var title: String
    var symbol: String
    var id: Int { tag }
}

// MARK: - 液态玻璃悬浮底栏

/// 自绘悬浮玻璃底栏：Material + 高光描边，替代原生 tabBar。
struct GlassTabBar: View {
    @Binding var selection: Int
    var showTransactions: Bool

    @AppStorage("tabBarStyle") private var tabBarStyle: String = "split"
    @AppStorage("showTabBarLabels") private var showTabBarLabels: Bool = true
    @AppStorage("themeColor") private var themeColor: String = "purple"

    private var theme: AppTheme { AppTheme.from(themeColor) }
    private var style: TabBarStyle { TabBarStyle.from(tabBarStyle) }

    private var items: [TabBarItem] {
        var list = [TabBarItem(tag: 0, title: "订阅", symbol: "rectangle.stack.fill")]
        if showTransactions {
            list.append(TabBarItem(tag: 1, title: "流水", symbol: "list.bullet.rectangle.fill"))
        }
        list.append(TabBarItem(tag: 2, title: "账单", symbol: "doc.text.fill"))
        list.append(TabBarItem(tag: 3, title: "设置", symbol: "gearshape.fill"))
        return list
    }

    var body: some View {
        Group {
            switch style {
            case .original:
                glassCapsule(items: items)
            case .split:
                splitBar
            case .rail:
                railBar
            case .capsule:
                compactCapsule
            case .dual:
                dualBar
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
        .animation(.spring(response: 0.38, dampingFraction: 0.78), value: selection)
        .animation(.easeInOut(duration: 0.25), value: tabBarStyle)
        .animation(.easeInOut(duration: 0.25), value: showTabBarLabels)
    }

    // MARK: 各样式

    /// 一条玻璃胶囊装下给定页签
    private func glassCapsule(items: [TabBarItem]) -> some View {
        HStack(spacing: 2) {
            ForEach(items) { item in
                itemButton(item, showLabel: showTabBarLabels)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(6)
        .glassBackground(Capsule())
    }

    /// 分体玻璃：左侧大胶囊（订阅/流水/账单）+ 右侧独立圆形玻璃按钮（设置）
    private var splitBar: some View {
        HStack(spacing: 12) {
            glassCapsule(items: items.filter { $0.tag != 3 })

            if let settings = items.first(where: { $0.tag == 3 }) {
                Button(action: { selection = settings.tag }) {
                    VStack(spacing: 2) {
                        Image(systemName: settings.symbol)
                            .font(.system(size: 21, weight: .semibold))
                        if showTabBarLabels {
                            Text(settings.title)
                                .font(.system(size: 10, weight: .medium))
                        }
                    }
                    .foregroundColor(selection == settings.tag ? theme.color : .primary)
                    .frame(width: 62, height: 62)
                    .background(
                        Circle().fill(theme.color.opacity(selection == settings.tag ? 0.20 : 0))
                    )
                    .glassBackground(Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// 线轨玻璃：细轨道 + 圆点指示滑动
    private var railBar: some View {
        ZStack {
            Capsule()
                .fill(Color.primary.opacity(0.14))
                .frame(height: 3)
                .padding(.horizontal, 44)

            HStack(spacing: 2) {
                ForEach(items) { item in
                    Button(action: { selection = item.tag }) {
                        VStack(spacing: 3) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 20, weight: .semibold))
                            Circle()
                                .fill(selection == item.tag ? theme.color : Color.clear)
                                .frame(width: 6, height: 6)
                                .scaleEffect(selection == item.tag ? 1 : 0.4)
                            if showTabBarLabels {
                                Text(item.title)
                                    .font(.system(size: 10, weight: .medium))
                            }
                        }
                        .foregroundColor(selection == item.tag ? theme.color : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
        }
        .padding(.vertical, 4)
        .glassBackground(Capsule())
    }

    /// 单胶囊玻璃：紧凑小胶囊居中，文字只显示在选中项上
    private var compactCapsule: some View {
        HStack {
            Spacer()
            HStack(spacing: 2) {
                ForEach(items) { item in
                    itemButton(item, showLabel: showTabBarLabels && selection == item.tag, compact: true)
                }
            }
            .padding(6)
            .glassBackground(Capsule())
            Spacer()
        }
    }

    /// 双岛玻璃：左岛订阅/流水，右岛账单/设置
    private var dualBar: some View {
        HStack(spacing: 12) {
            glassCapsule(items: items.filter { $0.tag == 0 || $0.tag == 1 })
            glassCapsule(items: items.filter { $0.tag == 2 || $0.tag == 3 })
        }
    }

    // MARK: 页签按钮

    private func itemButton(_ item: TabBarItem, showLabel: Bool, compact: Bool = false) -> some View {
        let selected = selection == item.tag
        return Button(action: { selection = item.tag }) {
            HStack(spacing: 5) {
                VStack(spacing: 2) {
                    Image(systemName: item.symbol)
                        .font(.system(size: 20, weight: .semibold))
                    if showLabel && !compact {
                        Text(item.title)
                            .font(.system(size: 10, weight: .medium))
                    }
                }
                if showLabel && compact {
                    Text(item.title)
                        .font(.system(size: 13, weight: .semibold))
                }
            }
            .foregroundColor(selected ? theme.color : .primary)
            .padding(.horizontal, compact ? 14 : 10)
            .padding(.vertical, showLabel && !compact ? 7 : 11)
            .background(
                Capsule()
                    .fill(theme.color.opacity(selected ? 0.18 : 0))
                    .overlay(
                        Capsule().stroke(Color.white.opacity(selected ? 0.35 : 0), lineWidth: 0.8)
                    )
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 底栏样式选择页

struct TabBarStylePickerView: View {
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "split"
    @AppStorage("themeColor") private var themeColor: String = "purple"

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("选一种悬浮底栏样式，点按立即生效。")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(TabBarStyle.allCases) { style in
                        Button(action: { tabBarStyle = style.rawValue }) {
                            VStack(alignment: .leading, spacing: 14) {
                                preview(for: style)
                                    .frame(height: 44)
                                HStack {
                                    Text(style.label)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    if tabBarStyle == style.rawValue {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(AppTheme.from(themeColor).color)
                                    }
                                }
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(Color(.secondarySystemGroupedBackground))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(tabBarStyle == style.rawValue
                                            ? AppTheme.from(themeColor).color
                                            : Color.clear,
                                            lineWidth: 2.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 100)
        }
        .pageBackground()
        .navigationTitle("底栏样式")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: 缩略预览（圆点 + 胶囊示意）

    private func dots(_ count: Int, selected: Int = 0) -> some View {
        HStack(spacing: 7) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == selected ? Color.primary : Color.primary.opacity(0.35))
                    .frame(width: 6, height: 6)
            }
        }
    }

    private func miniCapsule(_ count: Int, selected: Int = 0) -> some View {
        dots(count, selected: selected)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Capsule().fill(Color.primary.opacity(0.10)))
            .overlay(Capsule().stroke(Color.white.opacity(0.4), lineWidth: 0.8))
    }

    @ViewBuilder
    private func preview(for style: TabBarStyle) -> some View {
        switch style {
        case .original:
            miniCapsule(4)
        case .split:
            HStack(spacing: 8) {
                miniCapsule(3)
                dots(1)
                    .padding(9)
                    .background(Circle().fill(Color.primary.opacity(0.10)))
                    .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 0.8))
            }
        case .rail:
            ZStack {
                Capsule()
                    .fill(Color.primary.opacity(0.18))
                    .frame(width: 110, height: 2)
                HStack(spacing: 26) {
                    ForEach(0..<4, id: \.self) { index in
                        Circle()
                            .fill(index == 0 ? Color.primary : Color.primary.opacity(0.35))
                            .frame(width: index == 0 ? 9 : 6, height: index == 0 ? 9 : 6)
                    }
                }
            }
        case .capsule:
            miniCapsule(2)
        case .dual:
            HStack(spacing: 8) {
                miniCapsule(2)
                miniCapsule(2, selected: 1)
            }
        }
    }
}
