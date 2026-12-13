import SwiftUI

struct SubscriptionsView: View {
    @EnvironmentObject private var store: Store
    @State private var showingLibrary = false
    @State private var showingProfile = false
    @State private var editing: Subscription? = nil
    @State private var showingCardPicker = false
    @State private var sortAscending = true
    @State private var scrollProgress: CGFloat = 0
    /// 置顶长按拖排状态
    @State private var draggingPinnedId: UUID? = nil
    @State private var dragOffsetY: CGFloat = 0
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("signature") private var signature: String = ""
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
                .headerShrink(progress: scrollProgress)
                .trackScroll(coordinateSpaceName: "subsScroll", progress: $scrollProgress)
                .entrance(0)
                .plainRow()

            pinnedHeaderRow
                .entrance(1)
                .plainRow()

            pinnedSection
                .entrance(2)
                .plainRow()

            allHeaderRow
                .entrance(3)
                .plainRow()

            if sortedSubscriptions.isEmpty {
                Button(action: { showingLibrary = true }) {
                    EmptyCard(title: "暂无订阅记录", subtitle: "轻点添加第一份订阅")
                }
                .buttonStyle(PressableButtonStyle(scale: 0.98))
                .entrance(4)
                .transition(.opacity)
                .plainRow()
            } else {
                ForEach(Array(sortedSubscriptions.enumerated()), id: \.element.id) { index, sub in
                    Button(action: { editing = sub }) {
                        subscriptionRow(sub)
                    }
                    .buttonStyle(PressableButtonStyle(scale: 0.98))
                    .entrance(4 + index)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .plainRow()
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            store.deleteSubscription(sub)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                        Button {
                            editing = sub
                        } label: {
                            Label("编辑", systemImage: "pencil")
                        }
                        .tint(AppTheme.from(themeColor).color)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .coordinateSpace(name: "subsScroll")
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
            VStack(alignment: .leading, spacing: 3) {
                Text("Hi, \(greetingName)!")
                    .font(.system(size: 34, weight: .bold))
                    .fontWeight(.bold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if !signature.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text(signature)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            Button(action: { showingProfile = true }) {
                AvatarCircle(size: 48)
                    .nativeGlass(in: Circle(), interactive: true)
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("个人信息")
            CircleButton(systemName: "plus") {
                showingLibrary = true
            }
        }
        .padding(.top, 10)
    }

    private var pinnedHeaderRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("主要订阅")
                .font(.title2)
                .fontWeight(.bold)
            Spacer()
            Text("卡片数量 \(store.pinnedSubscriptions.count)/\(Store.maxPinned)")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .contentTransition(.numericText(value: Double(store.pinnedSubscriptions.count)))
                .animation(Motion.enabled ? Motion.snappy : nil,
                           value: store.pinnedSubscriptions.count)
        }
        .padding(.top, 10)
    }

    private var allHeaderRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("所有订阅")
                .font(.title2)
                .fontWeight(.bold)
            Spacer()
            Button(action: {
                withMotionAnimation(Motion.snappy) { sortAscending.toggle() }
            }) {
                HStack(spacing: 4) {
                    Text("续费日期")
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 12, weight: .semibold))
                        .rotationEffect(.degrees(sortAscending ? 0 : 180))
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
            .buttonStyle(PressableButtonStyle(scale: 0.94))
        }
        .padding(.top, 14)
    }

    // MARK: 主要订阅大卡

    private var pinnedSection: some View {
        ZStack(alignment: .bottomTrailing) {
            pinnedCardContent
                .cardStyle(padding: 22, cornerRadius: 36)

            chooseCardsButton
                .offset(x: -18, y: 26)
        }
        .padding(.bottom, 34)
        .animation(Motion.enabled ? Motion.spring : nil,
                   value: store.pinnedSubscriptions.count)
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
                .buttonStyle(PressableButtonStyle(scale: 0.98))

                Spacer(minLength: 96)

                Text("最多展示 \(Store.maxPinned) 张卡片")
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
                    .buttonStyle(PressableButtonStyle(scale: 0.98))
                    .scaleEffect(draggingPinnedId == sub.id ? 1.03 : 1)
                    .shadow(color: Color.black.opacity(draggingPinnedId == sub.id ? 0.18 : 0),
                            radius: 14, x: 0, y: 8)
                    .offset(y: draggingPinnedId == sub.id ? dragOffsetY : 0)
                    .zIndex(draggingPinnedId == sub.id ? 1 : 0)
                    .simultaneousGesture(pinnedDragGesture(sub))
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                Text("最多展示 \(Store.maxPinned) 张卡片")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
    }

    /// 置顶卡片长按拖动排序：长按浮起（缩放+阴影），拖过相邻行高一半即换位，松手弹性落位
    private func pinnedDragGesture(_ sub: Subscription) -> some Gesture {
        LongPressGesture(minimumDuration: 0.35)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .onChanged { value in
                guard Motion.enabled else { return }
                switch value {
                case .first(true):
                    if draggingPinnedId != sub.id {
                        draggingPinnedId = sub.id
                        dragOffsetY = 0
                        Haptics.medium()
                    }
                case .second(true, let drag):
                    guard draggingPinnedId == sub.id, let drag = drag else { return }
                    dragOffsetY = drag.translation.height
                    // 拖过约一行高（76pt）就与相邻置顶换位，并重置基准偏移
                    let rowHeight: CGFloat = 76
                    if dragOffsetY > rowHeight * 0.6 {
                        movePinned(sub, by: 1)
                        dragOffsetY -= rowHeight
                    } else if dragOffsetY < -rowHeight * 0.6 {
                        movePinned(sub, by: -1)
                        dragOffsetY += rowHeight
                    }
                default:
                    break
                }
            }
            .onEnded { _ in
                withMotionAnimation(Motion.liquid) {
                    draggingPinnedId = nil
                    dragOffsetY = 0
                }
            }
    }

    private func movePinned(_ sub: Subscription, by delta: Int) {
        var ids = store.pinnedSubscriptions.map { $0.id }
        guard let from = ids.firstIndex(of: sub.id) else { return }
        let to = from + delta
        guard ids.indices.contains(to) else { return }
        ids.swapAt(from, to)
        Haptics.selection()
        store.reorderPinned(ids: ids)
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
                .frame(width: 42, height: 42)
                Text("选择卡片")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            .padding(.leading, 8)
            .padding(.trailing, 20)
            .padding(.vertical, 8)
            .nativeGlass(in: Capsule(), interactive: true, tint: .black)
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func pinnedRow(_ sub: Subscription) -> some View {
        let renewal = sub.upcomingRenewal()
        let days = DateUtil.daysBetween(Date(), renewal)
        return HStack(spacing: 16) {
            IconBadge(symbol: sub.symbol, colorName: sub.colorName, size: 60, iconImage: sub.iconImage)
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
                Text(Format.money(sub.amount, currency: sub.currency))
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .numericRoll(sub.amount)
                Text(sub.cycle.shortLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .contentShape(Rectangle())
    }

    private func subscriptionRow(_ sub: Subscription) -> some View {
        HStack(spacing: 14) {
            IconBadge(symbol: sub.symbol, colorName: sub.colorName, size: 56, iconImage: sub.iconImage)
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
                Text(Format.money(sub.amount, currency: sub.currency))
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
        .padding(.horizontal, 16)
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
                            .transition(.scale.combined(with: .opacity))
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
        .transition(.opacity)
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
