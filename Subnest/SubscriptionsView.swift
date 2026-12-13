import SwiftUI

struct SubscriptionsView: View {
    @EnvironmentObject private var store: Store
    @State private var showingAdd = false
    @State private var editing: Subscription? = nil
    @State private var showingCardPicker = false
    @State private var sortAscending = true
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("cornerStyle") private var cornerStyle: String = "round"

    private var sortedSubscriptions: [Subscription] {
        let list = store.currentSubscriptions
        if sortAscending {
            return list.sorted { $0.upcomingRenewal() < $1.upcomingRenewal() }
        } else {
            return list.sorted { $0.upcomingRenewal() > $1.upcomingRenewal() }
        }
    }

    var body: some View {
        List {
            headerRow
                .plainRow()

            pinnedHeaderRow
                .plainRow()

            pinnedSection
                .plainRow()

            allHeaderRow
                .plainRow()

            if sortedSubscriptions.isEmpty {
                Button(action: { showingAdd = true }) {
                    EmptyCard(title: "巢里还空着", subtitle: "点这里添上第一份订阅")
                }
                .buttonStyle(.plain)
                .plainRow()
            } else {
                ForEach(sortedSubscriptions) { sub in
                    Button(action: { editing = sub }) {
                        subscriptionRow(sub)
                    }
                    .buttonStyle(.plain)
                    .plainRow()
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            store.deleteSubscription(sub)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .pageBackground()
        .sheet(isPresented: $showingAdd) {
            SubscriptionEditView(subscription: nil)
                .environmentObject(store)
        }
        .sheet(item: $editing) { sub in
            SubscriptionEditView(subscription: sub)
                .environmentObject(store)
        }
        .sheet(isPresented: $showingCardPicker) {
            ChooseCardsView()
                .environmentObject(store)
        }
    }

    // MARK: 顶部

    private var greetingName: String {
        let trimmed = nickname.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Subnest" : trimmed
    }

    private var headerRow: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Hi, \(greetingName)!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("今天也把订阅管得明明白白")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            CircleButton(systemName: "pin") {
                showingCardPicker = true
            }
            CircleButton(systemName: "plus") {
                showingAdd = true
            }
        }
        .padding(.top, 8)
    }

    private var pinnedHeaderRow: some View {
        HStack {
            Text("置顶订阅")
                .font(.title3)
                .fontWeight(.bold)
            Spacer()
            Text("已置顶 \(store.pinnedSubscriptions.count)/2")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var allHeaderRow: some View {
        HStack {
            Text("所有订阅")
                .font(.title3)
                .fontWeight(.bold)
            Spacer()
            Button(action: { sortAscending.toggle() }) {
                HStack(spacing: 4) {
                    Text("续费日期")
                    Image(systemName: sortAscending ? "arrow.up.arrow.down" : "arrow.down.arrow.up")
                        .font(.system(size: 12))
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: 置顶卡片

    @ViewBuilder
    private var pinnedSection: some View {
        if store.pinnedSubscriptions.isEmpty {
            VStack(alignment: .leading, spacing: 28) {
                Button(action: { showingAdd = true }) {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(.systemGray5))
                            Image(systemName: "plus")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .frame(width: 52, height: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("把第一份订阅放进巢里")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text("续费日和金额都记在这里，到期前提醒你")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)

                HStack {
                    Text("顶部最多置顶 2 份")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Spacer()
                    ThemeCapsuleButton(title: "管理置顶", systemName: "pin") {
                        showingCardPicker = true
                    }
                }
            }
            .cardStyle()
        } else {
            VStack(spacing: 12) {
                ForEach(store.pinnedSubscriptions) { sub in
                    Button(action: { editing = sub }) {
                        pinnedCard(sub)
                    }
                    .buttonStyle(.plain)
                }
                HStack {
                    Text("顶部最多置顶 2 份")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Spacer()
                    ThemeCapsuleButton(title: "管理置顶", systemName: "pin") {
                        showingCardPicker = true
                    }
                }
            }
        }
    }

    private func pinnedCard(_ sub: Subscription) -> some View {
        let renewal = sub.upcomingRenewal()
        let days = DateUtil.daysBetween(Date(), renewal)
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                IconBadge(symbol: sub.symbol, colorName: sub.colorName, size: 56)
                VStack(alignment: .leading, spacing: 4) {
                    Text(sub.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(sub.cycle == .buyout ? "买断" : "下次续费 \(Format.date(renewal))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(Format.money(sub.amount))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    Text(sub.cycle.shortLabel)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            if sub.cycle != .buyout {
                Text(days <= 0 ? "今天续费" : "还有 \(days) 天续费")
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundColor(days <= 3 ? .orange : AppTheme.from(themeColor).color)
            }
        }
        .cardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: CornerStyle.from(cornerStyle).radius, style: .continuous)
                .stroke(AppTheme.from(themeColor).color.opacity(0.35), lineWidth: 1.5)
        )
    }

    private func subscriptionRow(_ sub: Subscription) -> some View {
        HStack(spacing: 14) {
            IconBadge(symbol: sub.symbol, colorName: sub.colorName)
            VStack(alignment: .leading, spacing: 4) {
                Text(sub.name)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Text(sub.cycle == .buyout
                     ? "买断 · \(Format.date(sub.purchaseDate))"
                     : "\(sub.cycle.label) · 下次续费 \(Format.shortDate(sub.upcomingRenewal()))")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(Format.money(sub.amount))
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Text(sub.cycle.shortLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .cardStyle(padding: 14)
    }
}

// MARK: - 管理置顶

struct ChooseCardsView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if store.currentSubscriptions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "rectangle.stack")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("还没有订阅")
                            .font(.headline)
                        Text("先添加订阅，再回来挑要置顶的。")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .pageBackground()
                } else {
                    List {
                        Section {
                            ForEach(store.currentSubscriptions) { sub in
                                Button(action: { toggle(sub) }) {
                                    HStack(spacing: 12) {
                                        IconBadge(symbol: sub.symbol, colorName: sub.colorName, size: 40)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(sub.name)
                                                .foregroundColor(.primary)
                                            Text("\(Format.money(sub.amount))\(sub.cycle.shortLabel)")
                                                .font(.footnote)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: sub.isPinned ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 22))
                                            .foregroundColor(sub.isPinned ? AppTheme.from(themeColor).color : Color(.systemGray3))
                                    }
                                }
                                .buttonStyle(.plain)
                                .disabled(!sub.isPinned && store.pinnedSubscriptions.count >= 2)
                                .opacity(!sub.isPinned && store.pinnedSubscriptions.count >= 2 ? 0.4 : 1)
                            }
                        } footer: {
                            Text("最多置顶 2 份，显示在订阅页顶部。已选 \(store.pinnedSubscriptions.count)/2。")
                        }
                    }
                }
            }
            .navigationTitle("管理置顶")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private func toggle(_ sub: Subscription) {
        store.setPinned(sub, pinned: !sub.isPinned)
    }
}
