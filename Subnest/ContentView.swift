import SwiftUI

struct ContentView: View {
    @AppStorage("showTransactionsTab") private var showTransactionsTab: Bool = true
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @State private var selection: Int = 0

    var body: some View {
        // 原生 TabView 底栏：iOS 26 自动呈现原生液态玻璃悬浮栏
        TabView(selection: $selection) {
            SubscriptionsView()
                .tabItem {
                    Image(systemName: "rectangle.stack.fill")
                    Text("订阅")
                }
                .tag(0)

            if showTransactionsTab {
                TransactionsView()
                    .tabItem {
                        Image(systemName: "list.bullet.rectangle.fill")
                        Text("流水")
                    }
                    .tag(1)
            }

            BillView()
                .tabItem {
                    Image(systemName: "doc.text.fill")
                    Text("账单")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("设置")
                }
                .tag(3)
        }
        .tint(AppTheme.from(themeColor).color)
        .onChange(of: showTransactionsTab) { _, newValue in
            if !newValue && selection == 1 {
                selection = 0
            }
        }
    }
}
