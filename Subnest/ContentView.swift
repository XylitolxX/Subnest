import SwiftUI

struct ContentView: View {
    @AppStorage("showTransactionsTab") private var showTransactionsTab: Bool = true
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "original"
    @AppStorage("showTabBarLabels") private var showTabBarLabels: Bool = true
    @State private var selection: Int = 0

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
        // 隐藏原生 tabBar，底部 overlay 自绘 Dock（五种样式，质感为原生液态玻璃）
        TabView(selection: $selection) {
            SubscriptionsView()
                .toolbar(.hidden, for: .tabBar)
                .tag(0)

            if showTransactionsTab {
                TransactionsView()
                    .toolbar(.hidden, for: .tabBar)
                    .tag(1)
            }

            BillView()
                .toolbar(.hidden, for: .tabBar)
                .tag(2)

            SettingsView()
                .toolbar(.hidden, for: .tabBar)
                .tag(3)
        }
        .tint(AppTheme.from(themeColor).color)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 84)
        }
        .overlay(alignment: .bottom) {
            GlassDock(selection: $selection,
                      tabs: dockTabs,
                      style: DockStyle.from(tabBarStyle),
                      showLabels: showTabBarLabels)
        }
        .onChange(of: showTransactionsTab) { _, newValue in
            if !newValue && selection == 1 {
                selection = 0
            }
        }
    }
}
