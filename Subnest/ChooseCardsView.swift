import SwiftUI


// MARK: - 选择卡片（视觉语言同添加订阅页：玻璃取消/搜索胶囊 + 白卡列表）

struct ChooseCardsView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""
    @State private var showingLibrary = false
    @State private var bounceId: UUID? = nil

    private var filteredSubscriptions: [Subscription] {
        let keyword = searchText.trimmingCharacters(in: .whitespaces)
        let list = store.currentSubscriptions
            .sorted { $0.upcomingRenewal() < $1.upcomingRenewal() }
        guard !keyword.isEmpty else { return list }
        return list.filter {
            $0.name.localizedCaseInsensitiveContains(keyword)
                || $0.category.localizedCaseInsensitiveContains(keyword)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                        .entrance(0)
                    searchField
                        .entrance(1)
                    subtitleRow
                        .entrance(2)
                    if store.currentSubscriptions.isEmpty {
                        emptyCard
                    } else {
                        subscriptionCard
                    }
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationBarHidden(true)
            .sheet(isPresented: $showingLibrary) {
                ServiceLibraryView()
                    .environmentObject(store)
            }
        }
    }

    // MARK: 顶部

    private var header: some View {
        ZStack {
            Text("选择卡片")
                .font(.headline)
            HStack {
                Button(action: { dismiss() }) {
                    Text("取消")
                        .font(.body)
                        .foregroundColor(AppTheme.from(themeColor).color)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .nativeGlass(in: Capsule(), interactive: true)
                }
                .buttonStyle(PressableButtonStyle())
                Spacer()
            }
        }
        .padding(.top, 4)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("搜索订阅名称", text: $searchText)
                .autocorrectionDisabled()
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color(.systemGray3))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Design.pagePadding)
        .padding(.vertical, 12)
        .nativeGlass(in: Capsule())
    }

    private var subtitleRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("最多展示 \(Store.maxPinned) 张卡片")
                .font(.title3)
                .fontWeight(.bold)
            Spacer()
            Text("已选 \(store.pinnedSubscriptions.count)/\(Store.maxPinned)")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .contentTransition(.numericText(value: Double(store.pinnedSubscriptions.count)))
                .animation(Motion.enabled ? Motion.snappy : nil,
                           value: store.pinnedSubscriptions.count)
        }
        .padding(.top, 2)
    }

    // MARK: 列表

    private var subscriptionCard: some View {
        VStack(spacing: 0) {
            if filteredSubscriptions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 28))
                        .foregroundColor(.secondary)
                    Text("没找到这个订阅")
                        .font(.headline)
                    Text("换个关键词试试。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
            } else {
                ForEach(Array(filteredSubscriptions.enumerated()), id: \.element.id) { index, sub in
                    subscriptionRow(sub)
                    if index < filteredSubscriptions.count - 1 {
                        Divider()
                            .padding(.leading, 68)
                    }
                }
            }
        }
        .cardStyle(padding: 18)
        .animation(Motion.enabled ? Motion.snappy : nil, value: searchText)
    }

    private func subscriptionRow(_ sub: Subscription) -> some View {
        let full = !sub.isPinned && store.pinnedSubscriptions.count >= Store.maxPinned
        return HStack(spacing: 14) {
            IconBadge(symbol: sub.symbol, colorName: sub.colorName, size: 52, iconImage: sub.iconImage)
            VStack(alignment: .leading, spacing: 3) {
                Text(sub.name)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Text(rowSubtitle(sub))
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button(action: { toggle(sub) }) {
                HStack(spacing: 5) {
                    if sub.isPinned {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .symbolEffect(.bounce, value: sub.isPinned)
                            .transition(.softFade)
                    }
                    Text(sub.isPinned ? "已选" : "选择")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .foregroundColor(sub.isPinned ? .white : .primary)
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .nativeGlass(in: Capsule(), interactive: true,
                             tint: sub.isPinned ? AppTheme.from(themeColor).color : nil)
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(full)
        }
        .padding(.vertical, 12)
        .scaleEffect(bounceId == sub.id ? 1.02 : 1)
        .animation(Motion.enabled ? Motion.press : nil, value: bounceId)
        .opacity(full ? 0.4 : 1)
        .animation(Motion.enabled ? Motion.snappy : nil, value: full)
        .transition(.softFade)
    }

    private func rowSubtitle(_ sub: Subscription) -> String {
        let base = sub.cycle == .buyout
            ? "买断 · \(Format.date(sub.purchaseDate))"
            : "下次续费 \(Format.shortDate(sub.upcomingRenewal()))"
        return sub.category.isEmpty ? base : "\(sub.category) · \(base)"
    }

    // MARK: 空状态

    private var emptyCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "rectangle.stack")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            Text("还没有订阅")
                .font(.headline)
            Text("先添加订阅，再回来挑要展示的卡片。")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Button(action: { showingLibrary = true }) {
                Text("添加订阅")
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 11)
                    .nativeGlass(in: Capsule(), interactive: true,
                                 tint: AppTheme.from(themeColor).color)
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .cardStyle(padding: 18)
    }

    private func toggle(_ sub: Subscription) {
        Haptics.selection()
        bounceId = sub.id
        store.setPinned(sub, pinned: !sub.isPinned)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            if bounceId == sub.id { bounceId = nil }
        }
    }
}
