import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("showTransactionsTab") private var showTransactionsTab: Bool = true
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "original"
    @AppStorage("showTabBarLabels") private var showTabBarLabels: Bool = true
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true
    @State private var selection: Int = 0
    @ObservedObject private var motionScroll = MotionScroll.shared
    /// URL Scheme（subnest://add-transaction?...）带来的预填记账请求
    @State private var urlPrefill: TransactionPrefill? = nil

    private var dockStyle: DockStyle { DockStyle.from(tabBarStyle) }
    /// 原有样式直接用系统原生 TabView 底栏（iOS 26 真原生液态玻璃），
    /// 其余四种样式才隐藏原生栏、叠自绘 Dock
    private var usesNativeTabBar: Bool { dockStyle == .original }

    private var dockTabs: [DockTab] {
        var tabs = [DockTab(tag: 0, title: "订阅", symbol: "rectangle.stack.fill")]
        if showTransactionsTab {
            tabs.append(DockTab(tag: 1, title: "流水", symbol: "list.bullet.rectangle.fill"))
        }
        tabs.append(DockTab(tag: 2, title: "账单", symbol: "doc.text.fill"))
        tabs.append(DockTab(tag: 3, title: "设置", symbol: "gearshape.fill"))
        return tabs
    }

    var body: some View {
        TabView(selection: $selection) {
            SubscriptionsView()
                .modifier(TabSlideModifier(tag: 0, selection: selection))
                .tabItem { Label("订阅", systemImage: "rectangle.stack.fill") }
                .toolbar(usesNativeTabBar ? .visible : .hidden, for: .tabBar)
                .tag(0)

            if showTransactionsTab {
                TransactionsView()
                .modifier(TabSlideModifier(tag: 1, selection: selection))
                    .tabItem { Label("流水", systemImage: "list.bullet.rectangle.fill") }
                    .toolbar(usesNativeTabBar ? .visible : .hidden, for: .tabBar)
                    .tag(1)
            }

            BillView()
                .modifier(TabSlideModifier(tag: 2, selection: selection))
                .tabItem { Label("账单", systemImage: "doc.text.fill") }
                .toolbar(usesNativeTabBar ? .visible : .hidden, for: .tabBar)
                .tag(2)

            SettingsView()
                .modifier(TabSlideModifier(tag: 3, selection: selection))
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
                .toolbar(usesNativeTabBar ? .visible : .hidden, for: .tabBar)
                .tag(3)
        }
        .tint(AppTheme.from(themeColor).color)
        .safeAreaInset(edge: .bottom) {
            // 自绘 Dock 时给内容留出悬浮栏高度；原生底栏自带安全区，不占位
            Color.clear.frame(height: usesNativeTabBar ? 0 : Design.dockContentInset)
        }
        .overlay(alignment: .bottom) {
            if !usesNativeTabBar {
                GlassDock(selection: $selection,
                          tabs: dockTabs,
                          style: dockStyle,
                          showLabels: showTabBarLabels,
                          compact: motionScroll.dockCompact)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        // 切换 Dock 样式时容器形变/滑入滑出；主题色切换时全界面颜色平滑过渡
        .animation(animationsEnabled ? Motion.spring : nil, value: tabBarStyle)
        .animation(animationsEnabled ? .easeInOut(duration: 0.35) : nil, value: themeColor)
        .onChange(of: selection) { _, _ in
            Haptics.light()
        }
        .onChange(of: showTransactionsTab) { _, newValue in
            if !newValue && selection == 1 {
                selection = 0
            }
        }
        .onOpenURL { url in
            handleURL(url)
        }
        .sheet(item: $urlPrefill) { prefill in
            TransactionEditView(record: nil, presetType: prefill.type, prefill: prefill)
                .environmentObject(store)
        }
    }

    /// subnest://add-transaction?amount=12.5&note=午餐&type=expense
    /// 冷启动与已运行时都走 onOpenURL，解析后切到流水页并弹出预填表单
    private func handleURL(_ url: URL) {
        guard url.scheme?.lowercased() == "subnest" else { return }
        let host = url.host?.lowercased() ?? ""
        let path = url.path.lowercased()
        guard host == "add-transaction" || path.contains("add-transaction") else { return }

        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        func value(_ name: String) -> String? {
            items.first(where: { $0.name.lowercased() == name })?.value
        }

        var prefill = TransactionPrefill()
        if let amountText = value("amount"), let amount = Double(amountText), amount > 0 {
            prefill.amount = amount
        }
        if let note = value("note") {
            prefill.note = note
        }
        switch value("type")?.lowercased() {
        case "income":
            prefill.type = .income
        case "refund":
            prefill.type = .refund
        case "transfer":
            prefill.type = .transfer
        default:
            prefill.type = .expense
        }

        if showTransactionsTab {
            selection = 1
        }
        urlPrefill = prefill
    }
}


/// 页签切换渐进渐出：整页交叉渐隐渐显 + 微缩放 + 模糊消散，
/// 保留一点方向感（幅度小），selection 变化时柔和过渡。
struct TabSlideModifier: ViewModifier {
    var tag: Int
    var selection: Int
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true

    func body(content: Content) -> some View {
        let active = tag == selection
        let offset: CGFloat = active ? 0 : (tag > selection ? 16 : -16)
        return content
            .offset(x: animationsEnabled ? offset : 0)
            .opacity(active || !animationsEnabled ? 1 : 0)
            .scaleEffect(active || !animationsEnabled ? 1 : 0.98)
            .blur(radius: active || !animationsEnabled ? 0 : 5)
            .animation(animationsEnabled ? Motion.spring : nil, value: selection)
    }
}
