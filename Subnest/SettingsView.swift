import SwiftUI
import UIKit

// MARK: - 设置（主页面只留用户卡 + 分组入口，细项收进二级页）

struct SettingsView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("signature") private var signature: String = ""
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("appearance") private var appearance: String = "system"
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "original"
    @State private var scrollProgress: CGFloat = 0

    private var appearanceLabel: String {
        switch appearance {
        case "light": return "浅色"
        case "dark": return "深色"
        default: return "跟随系统"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("设置")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.top, 8)
                        .headerShrink(progress: scrollProgress)
                        .trackScroll(coordinateSpaceName: "settingsScroll", progress: $scrollProgress)
                        .entrance(0)

                    userCard
                        .entrance(1)

                    entryGroup(title: "账本与数据", index: 2) {
                        NavigationLink {
                            LedgerFlowSettingsView()
                                .environmentObject(store)
                        } label: {
                            SettingsEntryRow(icon: "folder", color: .blue,
                                             title: "账本与流水", value: store.currentLedger.name)
                        }
                        Divider()
                        NavigationLink {
                            DataToolsView()
                                .environmentObject(store)
                        } label: {
                            SettingsEntryRow(icon: "tray.and.arrow.down", color: .teal,
                                             title: "数据与导入", value: "导入 · 备份")
                        }
                    }

                    entryGroup(title: "外观与个性化", index: 3) {
                        NavigationLink {
                            PersonalizationView()
                        } label: {
                            SettingsEntryRow(icon: "paintpalette", color: .purple,
                                             title: "主题与外观", value: AppTheme.from(themeColor).label)
                        }
                        Divider()
                        NavigationLink {
                            DockIconSettingsView()
                        } label: {
                            SettingsEntryRow(icon: "dock.rectangle", color: .indigo,
                                             title: "底栏与图标", value: DockStyle.from(tabBarStyle).label)
                        }
                        Divider()
                        NavigationLink {
                            AppearanceModeView()
                        } label: {
                            SettingsEntryRow(icon: "circle.lefthalf.filled", color: .orange,
                                             title: "深浅模式", value: appearanceLabel)
                        }
                    }

                    entryGroup(title: "其他", index: 4) {
                        NavigationLink {
                            AboutView()
                        } label: {
                            SettingsEntryRow(icon: "info.circle", color: .gray,
                                             title: "关于", value: "版本 1.0")
                        }
                    }
                }
                .padding(Design.pagePadding)
                .padding(.bottom, 24)
            }
            .coordinateSpace(name: "settingsScroll")
            .pageBackground()
            .navigationBarHidden(true)
        }
    }

    private func entryGroup<Content: View>(title: String, index: Int,
                                           @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.leading, 4)
            VStack(spacing: 0) {
                content()
            }
            .cardStyle(padding: Design.cardPadding)
        }
        .entrance(index)
    }

    private var userCard: some View {
        NavigationLink {
            ProfileView()
        } label: {
            HStack(spacing: 16) {
                AvatarCircle(size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text(nickname.trimmingCharacters(in: .whitespaces).isEmpty ? "Subnest" : nickname)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    Text(signature.trimmingCharacters(in: .whitespaces).isEmpty
                         ? "个人信息 · 头像、昵称与签名" : signature)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(.systemGray3))
            }
            .cardStyle()
        }
        .buttonStyle(PressableButtonStyle(scale: 0.98))
    }
}

/// 设置入口行：图标 + 名称 + 当前值 + 箭头（二级/三级菜单统一）
struct SettingsEntryRow: View {
    var icon: String
    var color: Color
    var title: String
    var value: String = ""

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(color.opacity(0.15))
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            }
            .frame(width: 32, height: 32)
            Text(title)
                .foregroundColor(.primary)
            Spacer()
            if !value.isEmpty {
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(.systemGray3))
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

/// 二级页统一容器：玻璃返回圆钮 + 大标题 + 内容渐进渐出入场
struct SettingsSubpage<Content: View>: View {
    var title: String
    @ViewBuilder var content: () -> Content
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(width: 44, height: 44)
                            .nativeGlass(in: Circle(), interactive: true)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .accessibilityLabel("返回")
                    Text(title)
                        .font(.title)
                        .fontWeight(.bold)
                    Spacer()
                }
                .entrance(0)
                content()
            }
            .padding(Design.pagePadding)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationBarHidden(true)
    }
}

// MARK: - 二级页：账本与流水

struct LedgerFlowSettingsView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("showTransactionsTab") private var showTransactionsTab: Bool = true
    @AppStorage("budgetEnabled") private var budgetEnabled: Bool = true

    var body: some View {
        SettingsSubpage(title: "账本与流水") {
            VStack(spacing: 0) {
                NavigationLink {
                    LedgerManageView()
                        .environmentObject(store)
                } label: {
                    SettingsEntryRow(icon: "folder", color: .blue,
                                     title: "多账本管理", value: store.currentLedger.name)
                }
                Divider()
                Toggle("显示流水页面", isOn: $showTransactionsTab)
                    .padding(.vertical, 10)
                Divider()
                Toggle("流水预算", isOn: $budgetEnabled)
                    .padding(.vertical, 10)
            }
            .cardStyle(padding: Design.cardPadding)
            .entrance(1)
            Text("预算金额在流水页「更多 → 预算设置」里调整。")
                .font(.footnote)
                .foregroundColor(.secondary)
                .entrance(2)
        }
    }
}

// MARK: - 二级页：数据与导入

struct DataToolsView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        SettingsSubpage(title: "数据与导入") {
            VStack(spacing: 0) {
                NavigationLink {
                    BillImportView()
                        .environmentObject(store)
                } label: {
                    SettingsEntryRow(icon: "tray.and.arrow.down", color: .teal,
                                     title: "账单导入", value: "CSV")
                }
                Divider()
                NavigationLink {
                    DataBackupView()
                        .environmentObject(store)
                } label: {
                    SettingsEntryRow(icon: "externaldrive", color: .green,
                                     title: "数据备份", value: "导出 / 导入")
                }
                Divider()
                NavigationLink {
                    ShortcutsHelpView()
                } label: {
                    SettingsEntryRow(icon: "bolt", color: .orange,
                                     title: "快捷指令", value: "URL 记账")
                }
            }
            .cardStyle(padding: Design.cardPadding)
            .entrance(1)
        }
    }
}

// MARK: - 二级页：主题与外观

struct PersonalizationView: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("backgroundStyle") private var backgroundStyle: String = "gray"
    @AppStorage("cornerStyle") private var cornerStyle: String = "round"
    @AppStorage("glassCards") private var glassCards: Bool = false
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true

    var body: some View {
        SettingsSubpage(title: "主题与外观") {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("主题色")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    HStack(spacing: 14) {
                        ForEach(AppTheme.allCases) { theme in
                            Button(action: {
                                withMotionAnimation(.easeInOut(duration: 0.35)) {
                                    themeColor = theme.rawValue
                                }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(theme.color)
                                        .frame(width: 36, height: 36)
                                    if themeColor == theme.rawValue {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.white)
                                            .transition(.softFade)
                                    }
                                }
                            }
                            .buttonStyle(PressableButtonStyle(scale: 0.88))
                            .accessibilityLabel(theme.label)
                        }
                        Spacer()
                    }
                }
                Divider()
                optionRow(title: "背景风格",
                          options: BackgroundStyle.allCases.map { ($0.rawValue, $0.label) },
                          selection: $backgroundStyle)
                Divider()
                optionRow(title: "卡片圆角",
                          options: CornerStyle.allCases.map { ($0.rawValue, $0.label) },
                          selection: $cornerStyle)
                Divider()
                Toggle("液态玻璃卡片", isOn: $glassCards)
                Divider()
                Toggle("动效", isOn: $animationsEnabled)
            }
            .cardStyle(padding: Design.cardPadding)
            .entrance(1)
        }
    }

    private func optionRow(title: String, options: [(String, String)], selection: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            Picker(title, selection: selection) {
                ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                    Text(option.1).tag(option.0)
                }
            }
            .pickerStyle(.menu)
        }
    }
}

// MARK: - 二级页：底栏与图标

struct DockIconSettingsView: View {
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "original"
    @AppStorage("showTabBarLabels") private var showTabBarLabels: Bool = true
    @AppStorage("appIcon") private var appIcon: String = "default"

    private var appIconLabel: String {
        switch appIcon {
        case "ElegantNest": return "极简巢"
        case "SilkS": return "丝带 S"
        case "MoonWaves": return "月亮涟漪"
        case "Violet": return "紫色卡片巢"
        case "Teal": return "青绿钱包"
        case "Gold": return "黑金"
        case "Sunset": return "橙粉存钱罐"
        default: return "晨光玻璃"
        }
    }

    var body: some View {
        SettingsSubpage(title: "底栏与图标") {
            VStack(spacing: 0) {
                NavigationLink {
                    DockStylePickerView()
                } label: {
                    SettingsEntryRow(icon: "dock.rectangle", color: .indigo,
                                     title: "底栏样式", value: DockStyle.from(tabBarStyle).label)
                }
                Divider()
                Toggle("显示底栏文字", isOn: $showTabBarLabels)
                    .padding(.vertical, 10)
                Divider()
                NavigationLink {
                    AppIconPickerView()
                } label: {
                    SettingsEntryRow(icon: "app.badge", color: .pink,
                                     title: "应用图标", value: appIconLabel)
                }
            }
            .cardStyle(padding: Design.cardPadding)
            .entrance(1)
        }
    }
}

// MARK: - 二级页：深浅模式

struct AppearanceModeView: View {
    @AppStorage("appearance") private var appearance: String = "system"
    @AppStorage("themeColor") private var themeColor: String = "purple"

    var body: some View {
        SettingsSubpage(title: "深浅模式") {
            HStack(spacing: 12) {
                appearanceCard(value: "light", title: "Light", dark: false)
                appearanceCard(value: "dark", title: "Dark", dark: true)
                appearanceCard(value: "system", title: "跟随系统", dark: nil)
            }
            .cardStyle(padding: 14)
            .entrance(1)
        }
    }

    private func appearanceCard(value: String, title: String, dark: Bool?) -> some View {
        let selected = appearance == value
        return Button(action: {
            withMotionAnimation(Motion.snappy) { appearance = value }
        }) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(previewBackground(dark: dark))
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Capsule()
                                .fill(Color.gray.opacity(0.5))
                                .frame(width: 34, height: 6)
                            Spacer()
                            Image(systemName: dark == true ? "moon.fill" : (dark == false ? "sun.max.fill" : "circle.lefthalf.filled"))
                                .font(.system(size: 11))
                                .foregroundColor(dark == true ? .white : .primary)
                        }
                        HStack(spacing: 5) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color.purple.opacity(0.75))
                                .frame(height: 24)
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color.blue)
                                .frame(height: 24)
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color.black.opacity(0.8))
                                .frame(height: 24)
                        }
                    }
                    .padding(10)
                }
                .frame(height: 74)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(.systemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? AppTheme.from(themeColor).color : Color.clear, lineWidth: 2.5)
            )
        }
        .buttonStyle(PressableButtonStyle(scale: 0.97))
    }

    private func previewBackground(dark: Bool?) -> Color {
        switch dark {
        case .some(true): return Color(red: 0.12, green: 0.12, blue: 0.14)
        case .some(false): return .white
        case .none: return Color(.systemGray5)
        }
    }
}
