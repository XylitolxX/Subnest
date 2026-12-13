import SwiftUI

// MARK: - 底部 Dock 样式

/// 底栏样式，存 @AppStorage("tabBarStyle")。
/// 原有样式直接用系统原生 TabView 底栏（见 ContentView，不走自绘 Dock）；
/// 其余四种为自绘 Dock，质感走 nativeGlass（iOS 26 原生 glassEffect，低版本 Material 回退）
enum DockStyle: String, CaseIterable, Identifiable {
    case original
    case split
    case track
    case capsule
    case twin

    var id: String { rawValue }

    var label: String {
        switch self {
        case .original: return "原有样式"
        case .split: return "分体玻璃"
        case .track: return "线轨玻璃"
        case .capsule: return "单胶囊玻璃"
        case .twin: return "双岛玻璃"
        }
    }

    static func from(_ raw: String) -> DockStyle {
        DockStyle(rawValue: raw) ?? .original
    }
}

struct DockTab: Identifiable {
    var tag: Int
    var title: String
    var symbol: String

    var id: Int { tag }
}

/// 自绘悬浮 Dock：五种样式共用同一套页签与选中动画，容器质感为原生液态玻璃
struct GlassDock: View {
    @Binding var selection: Int
    var tabs: [DockTab]
    var style: DockStyle
    var showLabels: Bool
    /// 向下滚动时自动收窄：只显图标、高度略缩，停滚/上滚恢复（MotionScroll 驱动）
    var compact: Bool = false

    @Namespace private var highlightNamespace
    /// 每个页签的弹跳计数：只有被点的图标计数变化，symbolEffect 只弹它一个
    @State private var bounceCounts: [Int: Int] = [:]

    // 五种样式统一尺寸：与原生底栏约 64pt 内容高对齐，切换不跳动；
    // 收窄态统一 52pt、只显图标
    private var dockHeight: CGFloat { compact ? 52 : 64 }
    private var iconSize: CGFloat { compact ? 20 : 22 }
    private let labelSize: CGFloat = 11
    private var labelsVisible: Bool { showLabels && !compact }

    var body: some View {
        Group {
            switch style {
            case .original:
                dockCapsule(tabs: tabs, labelMode: .always, highlight: true)
            case .split:
                splitDock
            case .track:
                trackDock
            case .capsule:
                capsuleDock
            case .twin:
                twinDock
            }
        }
        .glassContainer(spacing: 10)
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
        .animation(Motion.enabled ? Motion.spring : nil, value: style)
        .animation(Motion.enabled ? Motion.liquid : nil, value: showLabels)
        .animation(Motion.enabled ? Motion.liquid : nil, value: compact)
    }

    // MARK: 五种样式

    /// 原有样式 / 通用长胶囊：页签平分，选中灰色胶囊高亮
    private func dockCapsule(tabs: [DockTab], labelMode: LabelMode, highlight: Bool) -> some View {
        HStack(spacing: 2) {
            ForEach(tabs) { tab in
                dockItem(tab: tab, labelMode: labelMode, highlight: highlight, expand: true)
            }
        }
        .padding(.horizontal, 6)
        .frame(height: dockHeight)
        .nativeGlass(in: Capsule(), interactive: true,
                         shadowOpacity: 0.18, shadowRadius: 18, shadowY: 8)
    }

    /// 分体玻璃：左大胶囊（除设置外）+ 右独立圆形玻璃按钮（设置）
    private var splitDock: some View {
        let mainTabs = tabs.filter { $0.tag != 3 }
        let settingsTab = tabs.first { $0.tag == 3 }
        return HStack(spacing: 10) {
            dockCapsule(tabs: mainTabs, labelMode: .always, highlight: true)
            if let settingsTab = settingsTab {
                Button(action: { select(settingsTab.tag) }) {
                    Image(systemName: settingsTab.symbol)
                        .font(.system(size: iconSize, weight: .semibold))
                        .symbolEffect(.bounce.up, value: bounceCounts[settingsTab.tag] ?? 0)
                        .scaleEffect(selection == settingsTab.tag ? 1.12 : 1)
                        .foregroundColor(selection == settingsTab.tag ? .primary : .secondary)
                        .frame(width: dockHeight, height: dockHeight)
                        .nativeGlass(in: Circle(), interactive: true,
                                     tint: selection == settingsTab.tag
                                         ? Color.primary.opacity(0.18) : nil,
                                     shadowOpacity: 0.18, shadowRadius: 18, shadowY: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(settingsTab.title)
            }
        }
    }

    /// 线轨玻璃：胶囊内一条细轨道，选中项下方圆点指示并滑动
    private var trackDock: some View {
        ZStack {
            Capsule()
                .fill(Color.primary.opacity(0.14))
                .frame(height: 3)
                .padding(.horizontal, 34)
                .offset(y: labelsVisible ? 21 : 13)
            HStack(spacing: 2) {
                ForEach(tabs) { tab in
                    trackItem(tab: tab)
                }
            }
            .padding(.horizontal, 6)
        }
        .frame(height: dockHeight)
        .nativeGlass(in: Capsule(), interactive: true,
                         shadowOpacity: 0.18, shadowRadius: 18, shadowY: 8)
    }

    private func trackItem(tab: DockTab) -> some View {
        let selected = selection == tab.tag
        return Button(action: { select(tab.tag) }) {
            VStack(spacing: 3) {
                Image(systemName: tab.symbol)
                    .font(.system(size: iconSize, weight: .semibold))
                    .symbolEffect(.bounce.up, value: bounceCounts[tab.tag] ?? 0)
                    .scaleEffect(selected ? 1.14 : 1)
                if labelsVisible {
                    Text(tab.title)
                        .font(.system(size: labelSize, weight: selected ? .semibold : .regular))
                }
                ZStack {
                    if selected {
                        Circle()
                            .fill(Color.primary)
                            .frame(width: 6, height: 6)
                            .matchedGeometryEffect(id: "dockDot", in: highlightNamespace)
                    } else {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(height: 8)
            }
            .foregroundColor(selected ? .primary : .secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
    }

    /// 单胶囊玻璃：紧凑小胶囊居中，只显图标，选中项带文字
    private var capsuleDock: some View {
        HStack {
            Spacer()
            HStack(spacing: 2) {
                ForEach(tabs) { tab in
                    dockItem(tab: tab, labelMode: .selectedOnly, highlight: true, expand: false)
                }
            }
            .padding(.horizontal, 6)
            .frame(height: dockHeight)
            .nativeGlass(in: Capsule(), interactive: true,
                         shadowOpacity: 0.18, shadowRadius: 18, shadowY: 8)
            Spacer()
        }
    }

    /// 双岛玻璃：左岛订阅/流水，右岛账单/设置（流水隐藏时自动重分）
    private var twinDock: some View {
        let leftCount = (tabs.count + 1) / 2
        let leftTabs = Array(tabs.prefix(leftCount))
        let rightTabs = Array(tabs.suffix(tabs.count - leftCount))
        return HStack(spacing: 10) {
            dockCapsule(tabs: leftTabs, labelMode: .always, highlight: true)
            dockCapsule(tabs: rightTabs, labelMode: .always, highlight: true)
        }
    }

    // MARK: 页签项

    private enum LabelMode {
        case always
        case selectedOnly
    }

    private func dockItem(tab: DockTab, labelMode: LabelMode, highlight: Bool, expand: Bool) -> some View {
        let selected = selection == tab.tag
        let labelVisible = labelsVisible && (labelMode == .always || selected)
        return Button(action: { select(tab.tag) }) {
            HStack(spacing: 6) {
                VStack(spacing: 3) {
                    Image(systemName: tab.symbol)
                        .font(.system(size: iconSize, weight: .semibold))
                        .symbolEffect(.bounce.up, value: bounceCounts[tab.tag] ?? 0)
                    .scaleEffect(selected ? 1.14 : 1)
                    if labelMode == .always && labelsVisible {
                        Text(tab.title)
                            .font(.system(size: labelSize, weight: selected ? .semibold : .regular))
                    }
                }
                if labelMode == .selectedOnly && labelVisible {
                    Text(tab.title)
                        .font(.system(size: 13, weight: .semibold))
                }
            }
            .foregroundColor(selected ? .primary : .secondary)
            .padding(.horizontal, expand ? 6 : 14)
            .frame(maxWidth: expand ? .infinity : nil, maxHeight: .infinity)
            .background {
                if highlight && selected {
                    Capsule()
                        .fill(Color.primary.opacity(0.12))
                        .padding(.vertical, 6)
                        .matchedGeometryEffect(id: "dockHighlight", in: highlightNamespace)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
    }

    private func select(_ tag: Int) {
        if Motion.enabled {
            bounceCounts[tag, default: 0] += 1
        }
        withMotionAnimation(Motion.liquid) {
            selection = tag
        }
    }
}

// MARK: - 底栏样式选择页

struct DockStylePickerView: View {
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "original"
    @AppStorage("themeColor") private var themeColor: String = "purple"

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("选一种底部 Dock 样式，点按立即生效。原有样式是系统原生液态玻璃底栏，其余四种为原生液态玻璃悬浮 Dock。")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(DockStyle.allCases) { style in
                        styleCard(style)
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 110)
        }
        .pageBackground()
        .navigationTitle("底栏样式")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func styleCard(_ style: DockStyle) -> some View {
        let selected = DockStyle.from(tabBarStyle) == style
        return Button(action: {
            withMotionAnimation(Motion.snappy) {
                tabBarStyle = style.rawValue
            }
        }) {
            VStack(alignment: .leading, spacing: 12) {
                preview(for: style)
                    .frame(height: 46)
                    .frame(maxWidth: .infinity)
                HStack(spacing: 5) {
                    Text(style.label)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    Spacer()
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppTheme.from(themeColor).color)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Palette.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(selected ? AppTheme.from(themeColor).color : Color.clear, lineWidth: 2.5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: 缩略预览（迷你玻璃 Dock：nativeGlass 容器 + 圆点，预览本身带液态玻璃感）

    @ViewBuilder
    private func preview(for style: DockStyle) -> some View {
        Group {
            switch style {
            case .original:
                previewCapsule(dots: 4, highlightedFirst: true)
            case .split:
                HStack(spacing: 8) {
                    previewCapsule(dots: 3, highlightedFirst: true)
                    Circle()
                        .fill(Color.secondary)
                        .frame(width: 9, height: 9)
                        .frame(width: 40, height: 40)
                        .nativeGlass(in: Circle())
                }
            case .track:
                ZStack {
                    Capsule()
                        .fill(Color.primary.opacity(0.16))
                        .frame(height: 3)
                        .padding(.horizontal, 22)
                        .offset(y: 10)
                    HStack {
                        ForEach(0..<4, id: \.self) { index in
                            VStack(spacing: 5) {
                                Circle()
                                    .fill(index == 0 ? Color.primary : Color.secondary)
                                    .frame(width: 10, height: 10)
                                Circle()
                                    .fill(index == 0 ? Color.primary : Color.clear)
                                    .frame(width: 5, height: 5)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 8)
                }
                .frame(height: 42)
                .nativeGlass(in: Capsule())
            case .capsule:
                HStack {
                    Spacer()
                    previewCapsule(dots: 4, highlightedFirst: true)
                        .frame(width: 118)
                    Spacer()
                }
            case .twin:
                HStack(spacing: 8) {
                    previewCapsule(dots: 2, highlightedFirst: true)
                    previewCapsule(dots: 2, highlightedFirst: false)
                }
            }
        }
        .glassContainer(spacing: 8)
    }

    private func previewCapsule(dots: Int, highlightedFirst: Bool) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<dots, id: \.self) { index in
                ZStack {
                    if highlightedFirst && index == 0 {
                        Capsule()
                            .fill(Color.primary.opacity(0.12))
                    }
                    Circle()
                        .fill(highlightedFirst && index == 0 ? Color.primary : Color.secondary)
                        .frame(width: 10, height: 10)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 32)
            }
        }
        .padding(5)
        .nativeGlass(in: Capsule())
    }
}
