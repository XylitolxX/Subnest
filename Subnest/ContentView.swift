import SwiftUI

struct ContentView: View {
    @AppStorage("showTransactionsTab") private var showTransactionsTab: Bool = true
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @State private var selection: Int = 0

    var body: some View {
        TabView(selection: $selection) {
            SubscriptionsView()
                .tabItem {
                    Image(systemName: "rectangle.stack.fill")
                    Text("订阅")
                }
                .tag(0)
                .toolbar(.hidden, for: .tabBar)

            if showTransactionsTab {
                TransactionsView()
                    .tabItem {
                        Image(systemName: "list.bullet.rectangle.fill")
                        Text("流水")
                    }
                    .tag(1)
                    .toolbar(.hidden, for: .tabBar)
            }

            BillView()
                .tabItem {
                    Image(systemName: "doc.text.fill")
                    Text("账单")
                }
                .tag(2)
                .toolbar(.hidden, for: .tabBar)

            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("设置")
                }
                .tag(3)
                .toolbar(.hidden, for: .tabBar)
        }
        .tint(AppTheme.from(themeColor).color)
        // 给页面内容留出悬浮底栏的高度，避免最后一行被遮挡
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 86)
        }
        .overlay(alignment: .bottom) {
            GlassTabBar(selection: $selection, showTransactions: showTransactionsTab)
        }
        .onChange(of: showTransactionsTab) { _, newValue in
            if !newValue && selection == 1 {
                selection = 0
            }
        }
    }
}
