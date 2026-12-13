import SwiftUI

struct SubscriptionsView: View {
    @EnvironmentObject private var store: Store
    @State private var showingLibrary = false
    @State private var showingProfile = false
    @State private var editing: Subscription? = nil
    @State private var showingCardPicker = false
    @State private var sortAscending = true
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("themeColor") private var themeColor: String = "purple"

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
                Button(action: { showingLibrary = true }) {
                    EmptyCard(title: "暂无订阅记录", subtitle: "轻点添加第一份订阅")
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
        .sheet(isPresented: $showingLibrary) {
            ServiceLibraryView()
                .environmentObject(store)
        }
        .sheet(isPresented: $showingProfile) {
            ProfileView()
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
        HStack(alignment: .center, spacing: 12) {
            Text("Hi, \(greetingName)!")
                .font(.largeTitle)
                .fontWeight(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer()
            Button(action: { showingProfile = true }) {
                AvatarCircle(size: 48)
                    .nativeGlass(in: Circle(), interactive: true)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("个人信息")
            CircleButton(systemName: "plus") {
                showingLibrary = true
            }
        }
        .padding(.top, 8)
    }

    private var pinnedHeaderRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("主要订阅")
                .font(.title2)
                .fontWeight(.bold)
            Spacer()
            Text("卡片数量 \(store.pinnedSubscriptions.count)/2")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 10)
    }

    private var allHeaderRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("所有订阅")
                .font(.title2)
                .fontWeight(.bold)
            Spacer()
            Button(action: { sortAscending.toggle() }) {
                HStack(spacing: 4) {
                    Text("续费日期")
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 12, weight: .semibold))
                        .rotationEffect(.degrees(sortAscending ? 0 : 180))
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 14)
    }

    // MARK: 主要订阅大卡

    private var pinnedSection: some View {
        ZStack(alignment: .bottomTrailing) {
            pinnedCardContent
                .cardStyle(padding: 20, cornerRadius: 32)

            chooseCardsButton
                .offset(x: -18, y: 24)
        }
        .padding(.bottom, 30)
    }

    @ViewBuilder
    private var pinnedCardContent: some View {
        if store.pinnedSubscriptions.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Button(action: { showingLibrary = true }) {
                    HStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color(.systemGray5))
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .frame(width: 60, height: 60)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("添加第一份订阅")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            Text("记录订阅，掌握每次续费")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Spacer(minLength: 84)

                Text("最多展示 2 张卡片")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        } else {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(store.pinnedSubscriptions.enumerated()), id: \.element.id) { index, sub in
                    if index > 0 {
                        Divider()
                    }
                    Button(action: { editing = sub }) {
                        pinnedRow(sub)
                    }
                    .buttonStyle(.plain)
                }

                Text("最多展示 2 张卡片")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
    }

    private var chooseCardsButton: some View {
        Button(action: { showingCardPicker = true }) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(Color.white)
                    Image(systemName: "rectangle.on.rectangle")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                }
                .frame(width: 38, height: 38)
                Text("选择卡片")
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            .padding(.leading, 8)
            .padding(.trailing, 20)
            .padding(.vertical, 8)
            .nativeGlass(in: Capsule(), interactive: true, tint: .black)
        }
        .buttonStyle(.plain)
    }

    private func pinnedRow(_ sub: Subscription) -> some View {
        let renewal = sub.upcomingRenewal()
        let days = DateUtil.daysBetween(Date(), renewal)
        return HStack(spacing: 16) {
            IconBadge(symbol: sub.symbol, colorName: sub.colorName, size: 60)
            VStack(alignment: .leading, spacing: 5) {
                Text(sub.name)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                Text(sub.cycle == .buyout
                     ? "买断 · \(Format.date(sub.purchaseDate))"
                     : "下次续费 \(Format.date(renewal))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                if sub.cycle != .buyout {
                    Text(days <= 0 ? "今天续费" : "还有 \(days) 天续费")
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundColor(days <= 3 ? .orange : AppTheme.from(themeColor).color)
                }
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
        .contentShape(Rectangle())
    }

    private func subscriptionRow(_ sub: Subscription) -> some View {
        HStack(spacing: 14) {
            IconBadge(symbol: sub.symbol, colorName: sub.colorName, size: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(sub.name)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Text(rowSubtitle(sub))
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
        .cardStyle(padding: 16, cornerRadius: 28)
    }

    private func rowSubtitle(_ sub: Subscription) -> String {
        let base = sub.cycle == .buyout
            ? "买断 · \(Format.date(sub.purchaseDate))"
            : "\(sub.cycle.label) · 下次续费 \(Format.shortDate(sub.upcomingRenewal()))"
        return sub.category.isEmpty ? base : "\(sub.category) · \(base)"
    }
}

// MARK: - 选择卡片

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
                        Text("先添加订阅，再回来挑要展示的卡片。")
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
                            Text("最多展示 2 张卡片，在订阅页主要订阅区。已选 \(store.pinnedSubscriptions.count)/2。")
                        }
                    }
                }
            }
            .navigationTitle("选择卡片")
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
