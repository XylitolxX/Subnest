import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("showTransactionsTab") private var showTransactionsTab: Bool = true
    @AppStorage("budgetEnabled") private var budgetEnabled: Bool = true
    @AppStorage("appearance") private var appearance: String = "system"
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("backgroundStyle") private var backgroundStyle: String = "gray"
    @AppStorage("cornerStyle") private var cornerStyle: String = "round"
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("signature") private var signature: String = ""
    @AppStorage("appIcon") private var appIcon: String = "default"
    @AppStorage("glassCards") private var glassCards: Bool = false
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "original"
    @AppStorage("showTabBarLabels") private var showTabBarLabels: Bool = true
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true
    @State private var scrollProgress: CGFloat = 0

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

    var body: some View {
        NavigationStack {
            ScrollView {
                // 滚动联动坐标系见下方 coordinateSpace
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

                    VStack(alignment: .leading, spacing: 10) {
                        Text("功能")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
                        VStack(spacing: 0) {
                            Toggle("显示流水页面", isOn: $showTransactionsTab)
                                .padding(.vertical, 6)
                            Divider()
                            NavigationLink {
                                LedgerManageView()
                                    .environmentObject(store)
                            } label: {
                                HStack {
                                    Text("多账本管理")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text(store.currentLedger.name)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(Color(.systemGray3))
                                }
                                .padding(.vertical, 10)
                            }
                            Divider()
                            Toggle("流水预算设置", isOn: $budgetEnabled)
                                .padding(.vertical, 6)
                            Divider()
                            NavigationLink {
                                BillImportView()
                                    .environmentObject(store)
                            } label: {
                                settingsRow(title: "账单导入", value: "CSV")
                            }
                            Divider()
                            NavigationLink {
                                DataBackupView()
                                    .environmentObject(store)
                            } label: {
                                settingsRow(title: "数据备份", value: "导出 / 导入")
                            }
                            Divider()
                            NavigationLink {
                                ShortcutsHelpView()
                            } label: {
                                settingsRow(title: "快捷指令", value: "URL 记账")
                            }
                        }
                        .cardStyle(padding: 18)
                    }
                    .entrance(2)


                    VStack(alignment: .leading, spacing: 10) {
                        Text("个性化")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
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
                                                        .transition(.scale.combined(with: .opacity))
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
                            Divider()
                            NavigationLink {
                                DockStylePickerView()
                            } label: {
                                HStack {
                                    Text("底栏样式")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text(DockStyle.from(tabBarStyle).label)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(Color(.systemGray3))
                                }
                            }
                            Divider()
                            Toggle("显示底栏文字", isOn: $showTabBarLabels)
                            Divider()
                            NavigationLink {
                                AppIconPickerView()
                            } label: {
                                HStack {
                                    Text("应用图标")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text(appIconLabel)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(Color(.systemGray3))
                                }
                            }
                        }
                        .cardStyle(padding: 18)
                    }
                    .entrance(3)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("外观")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
                        HStack(spacing: 12) {
                            appearanceCard(value: "light", title: "Light", dark: false)
                            appearanceCard(value: "dark", title: "Dark", dark: true)
                            appearanceCard(value: "system", title: "跟随系统", dark: nil)
                        }
                        .cardStyle(padding: 14)
                    }
                    .entrance(4)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("其他")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
                        VStack(spacing: 0) {
                            NavigationLink {
                                AboutView()
                            } label: {
                                HStack {
                                    Text("关于")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text("版本 1.0")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(Color(.systemGray3))
                                }
                                .padding(.vertical, 10)
                            }
                        }
                        .cardStyle(padding: 18)
                    }
                    .entrance(5)
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .coordinateSpace(name: "settingsScroll")
            .pageBackground()
            .navigationBarHidden(true)
        }
    }

    private func settingsRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.primary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(.systemGray3))
        }
        .padding(.vertical, 10)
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

// MARK: - 多账本管理

struct LedgerManageView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @State private var showingAdd = false
    @State private var renaming: Ledger? = nil

    var body: some View {
        List {
            Section {
                ForEach(store.ledgers) { ledger in
                    HStack(spacing: 12) {
                        Image(systemName: ledger.id == store.currentLedgerId ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundColor(ledger.id == store.currentLedgerId ? AppTheme.from(themeColor).color : Color(.systemGray3))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ledger.name)
                                .fontWeight(ledger.id == store.currentLedgerId ? .semibold : .regular)
                            Text(ledgerSummary(ledger))
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button(action: { renaming = ledger }) {
                            Image(systemName: "pencil")
                                .foregroundColor(AppTheme.from(themeColor).color)
                        }
                        .buttonStyle(.plain)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        store.switchLedger(ledger)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            store.deleteLedger(ledger)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                        .disabled(store.ledgers.count <= 1)
                    }
                }
            } footer: {
                Text("点按账本切换为当前账本；删除账本会同时删除其中的订阅与流水，且至少保留一个账本。")
            }
        }
        .navigationTitle("多账本管理")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showingAdd = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            LedgerEditView(ledger: nil)
                .environmentObject(store)
        }
        .sheet(item: $renaming) { ledger in
            LedgerEditView(ledger: ledger)
                .environmentObject(store)
        }
    }

    private func ledgerSummary(_ ledger: Ledger) -> String {
        let subCount = store.subscriptions.filter { $0.ledgerId == ledger.id }.count
        let txCount = store.transactions.filter { $0.ledgerId == ledger.id }.count
        return "\(subCount) 份订阅 · \(txCount) 笔流水"
    }
}

struct LedgerEditView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    private let ledger: Ledger?
    @State private var name: String

    init(ledger: Ledger?) {
        self.ledger = ledger
        _name = State(initialValue: ledger?.name ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("账本名称，如 日常 / 工作", text: $name)
                }
            }
            .navigationTitle(ledger == nil ? "新建账本" : "重命名账本")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if let ledger = ledger {
                            store.renameLedger(ledger, name: name)
                        } else {
                            store.addLedger(name: name)
                        }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - 关于

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 16) {
                    Image("LaunchIcon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Subnest")
                            .font(.title3)
                            .fontWeight(.bold)
                        Text("版本 1.0")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .cardStyle()

                VStack(alignment: .leading, spacing: 10) {
                    Text("关于这个 App")
                        .font(.headline)
                    Text("Subnest 是你的订阅小窝：每份订阅的续费日、金额都记在这里，日常流水也一并收好。所有功能直接可用，没有付费墙。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("统计口径：循环订阅按续费计划计入，买断仅在购买日期计入一次；流水按消费日期计入，退款会抵扣当月流水支出。订阅与流水独立统计，不会自动合并或去重。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("数据只保存在这台手机本地，不联网、不注册账号。卸载 App 会删除全部数据，请在设置→数据备份里定期导出备份。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .cardStyle()
            }
            .padding(16)
        }
        .pageBackground()
        .navigationTitle("关于")
        .navigationBarTitleDisplayMode(.inline)
    }
}


// MARK: - 应用图标

struct AppIconOption: Identifiable {
    var id: String
    var label: String
    /// 传给 setAlternateIconName 的名字；nil 表示默认图标
    var alternateName: String?
    /// 预览图在 bundle 里的文件名（不带扩展名）；默认图标用渐变模拟
    var previewName: String?
}

struct AppIconPickerView: View {
    @AppStorage("appIcon") private var appIcon: String = "default"
    @State private var errorMessage: String? = nil

    private let options: [AppIconOption] = [
        AppIconOption(id: "default", label: "晨光玻璃", alternateName: nil, previewName: nil),
        AppIconOption(id: "ElegantNest", label: "极简巢", alternateName: "ElegantNest", previewName: "AppIcon-ElegantNest"),
        AppIconOption(id: "SilkS", label: "丝带 S", alternateName: "SilkS", previewName: "AppIcon-SilkS"),
        AppIconOption(id: "MoonWaves", label: "月亮涟漪", alternateName: "MoonWaves", previewName: "AppIcon-MoonWaves"),
        AppIconOption(id: "Violet", label: "紫色卡片巢", alternateName: "Violet", previewName: "AppIcon-Violet"),
        AppIconOption(id: "Teal", label: "青绿钱包", alternateName: "Teal", previewName: "AppIcon-Teal"),
        AppIconOption(id: "Gold", label: "黑金", alternateName: "Gold", previewName: "AppIcon-Gold"),
        AppIconOption(id: "Sunset", label: "橙粉存钱罐", alternateName: "Sunset", previewName: "AppIcon-Sunset")
    ]

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("选一个喜欢的图标，点按立即更换桌面图标。")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(options) { option in
                        Button(action: { select(option) }) {
                            VStack(spacing: 10) {
                                preview(for: option)
                                    .frame(width: 84, height: 84)
                                    .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 19, style: .continuous)
                                            .stroke(appIcon == option.id ? Color.accentColor : Color.clear, lineWidth: 3)
                                    )
                                HStack(spacing: 4) {
                                    Text(option.label)
                                        .font(.subheadline)
                                        .foregroundColor(.primary)
                                    if appIcon == option.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.accentColor)
                                            .transition(.scale.combined(with: .opacity))
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(PressableButtonStyle(scale: 0.97))
                        .cardStyle(padding: 8)
                    }
                }
                .animation(Motion.enabled ? Motion.snappy : nil, value: appIcon)

                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundColor(.red)
                }
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationTitle("应用图标")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // 以系统当前图标为准同步选中状态
            if let current = UIApplication.shared.alternateIconName {
                appIcon = current
            } else {
                appIcon = "default"
            }
        }
    }

    @ViewBuilder
    private func preview(for option: AppIconOption) -> some View {
        if let previewName = option.previewName,
           let uiImage = UIImage(named: previewName) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            // 默认图标用开屏同款 LaunchIcon 图片预览
            Image("LaunchIcon")
                .resizable()
                .scaledToFill()
        }
    }

    private func select(_ option: AppIconOption) {
        guard UIApplication.shared.supportsAlternateIcons else {
            errorMessage = "当前环境不支持更换应用图标。"
            return
        }
        UIApplication.shared.setAlternateIconName(option.alternateName) { error in
            DispatchQueue.main.async {
                if let error = error {
                    errorMessage = "更换失败：\(error.localizedDescription)"
                } else {
                    errorMessage = nil
                    appIcon = option.id
                }
            }
        }
    }
}
