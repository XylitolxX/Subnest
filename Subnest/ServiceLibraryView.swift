import SwiftUI

// MARK: - 预置服务库

struct ServicePreset: Identifiable {
    var id: String { name }
    var name: String
    var category: String
    var symbol: String
    /// 品牌色块颜色（自绘色块 + SF Symbol，不用真实商标图片）
    var brandColor: Color
    /// 预填到编辑表单的颜色名（Palette 里的名字）
    var colorName: String

    var prefill: SubscriptionPrefill {
        SubscriptionPrefill(name: name, category: category, symbol: symbol, colorName: colorName)
    }
}

struct ServiceCategory: Identifiable {
    var id: String { name }
    var name: String
    var symbol: String
    var color: Color
}

enum ServiceLibrary {
    static let categories: [ServiceCategory] = [
        ServiceCategory(name: "全部", symbol: "square.grid.2x2.fill", color: .gray),
        ServiceCategory(name: "影音娱乐", symbol: "play.tv.fill", color: .red),
        ServiceCategory(name: "音乐", symbol: "music.note", color: .pink),
        ServiceCategory(name: "云存储", symbol: "cloud.fill", color: .blue),
        ServiceCategory(name: "工具效率", symbol: "wrench.and.screwdriver.fill", color: .orange),
        ServiceCategory(name: "购物会员", symbol: "cart.fill", color: .orange),
        ServiceCategory(name: "游戏", symbol: "gamecontroller.fill", color: .indigo),
        ServiceCategory(name: "阅读资讯", symbol: "book.fill", color: .teal),
        ServiceCategory(name: "健身健康", symbol: "heart.fill", color: .green)
    ]

    static let presets: [ServicePreset] = [
        // 影音娱乐
        ServicePreset(name: "腾讯视频", category: "影音娱乐", symbol: "play.tv.fill",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.95), colorName: "blue"),
        ServicePreset(name: "爱奇艺", category: "影音娱乐", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.10, green: 0.75, blue: 0.35), colorName: "green"),
        ServicePreset(name: "芒果TV", category: "影音娱乐", symbol: "tv.fill",
                      brandColor: Color(red: 0.98, green: 0.45, blue: 0.10), colorName: "orange"),
        ServicePreset(name: "优酷", category: "影音娱乐", symbol: "play.circle.fill",
                      brandColor: Color(red: 0.15, green: 0.65, blue: 0.95), colorName: "blue"),
        ServicePreset(name: "哔哩哔哩", category: "影音娱乐", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.98, green: 0.45, blue: 0.62), colorName: "pink"),
        ServicePreset(name: "咪咕视频", category: "影音娱乐", symbol: "tv.fill",
                      brandColor: Color(red: 0.85, green: 0.15, blue: 0.25), colorName: "red"),
        ServicePreset(name: "Netflix", category: "影音娱乐", symbol: "film.fill",
                      brandColor: Color(red: 0.75, green: 0.05, blue: 0.10), colorName: "red"),
        ServicePreset(name: "YouTube Premium", category: "影音娱乐", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.95, green: 0.10, blue: 0.10), colorName: "red"),
        // 音乐
        ServicePreset(name: "QQ音乐", category: "音乐", symbol: "music.note",
                      brandColor: Color(red: 0.10, green: 0.78, blue: 0.45), colorName: "green"),
        ServicePreset(name: "酷狗音乐", category: "音乐", symbol: "music.note",
                      brandColor: Color(red: 0.10, green: 0.45, blue: 0.95), colorName: "blue"),
        ServicePreset(name: "网易云音乐", category: "音乐", symbol: "music.note",
                      brandColor: Color(red: 0.85, green: 0.15, blue: 0.18), colorName: "red"),
        ServicePreset(name: "Apple Music", category: "音乐", symbol: "music.note",
                      brandColor: Color(red: 0.95, green: 0.25, blue: 0.38), colorName: "pink"),
        ServicePreset(name: "Spotify", category: "音乐", symbol: "headphones",
                      brandColor: Color(red: 0.12, green: 0.72, blue: 0.35), colorName: "green"),
        // 云存储
        ServicePreset(name: "iCloud+", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.20, green: 0.55, blue: 0.98), colorName: "blue"),
        ServicePreset(name: "百度网盘", category: "云存储", symbol: "externaldrive.fill",
                      brandColor: Color(red: 0.20, green: 0.45, blue: 0.98), colorName: "blue"),
        ServicePreset(name: "夸克网盘", category: "云存储", symbol: "externaldrive.fill",
                      brandColor: Color(red: 0.35, green: 0.30, blue: 0.95), colorName: "indigo"),
        ServicePreset(name: "阿里云盘", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.45, green: 0.35, blue: 0.98), colorName: "purple"),
        // 工具效率
        ServicePreset(name: "WPS会员", category: "工具效率", symbol: "doc.text.fill",
                      brandColor: Color(red: 0.92, green: 0.25, blue: 0.20), colorName: "red"),
        ServicePreset(name: "ChatGPT Plus", category: "工具效率", symbol: "sparkles",
                      brandColor: Color(red: 0.08, green: 0.55, blue: 0.48), colorName: "teal"),
        ServicePreset(name: "Notion", category: "工具效率", symbol: "note.text",
                      brandColor: Color(red: 0.15, green: 0.15, blue: 0.17), colorName: "black"),
        ServicePreset(name: "印象笔记", category: "工具效率", symbol: "leaf.fill",
                      brandColor: Color(red: 0.15, green: 0.70, blue: 0.40), colorName: "green"),
        // 购物会员
        ServicePreset(name: "88VIP", category: "购物会员", symbol: "crown.fill",
                      brandColor: Color(red: 0.85, green: 0.55, blue: 0.15), colorName: "orange"),
        ServicePreset(name: "京东PLUS", category: "购物会员", symbol: "bag.fill",
                      brandColor: Color(red: 0.90, green: 0.15, blue: 0.20), colorName: "red"),
        ServicePreset(name: "美团会员", category: "购物会员", symbol: "ticket.fill",
                      brandColor: Color(red: 0.98, green: 0.75, blue: 0.10), colorName: "orange"),
        ServicePreset(name: "饿了么会员", category: "购物会员", symbol: "fork.knife",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.98), colorName: "blue"),
        // 游戏
        ServicePreset(name: "Nintendo Switch Online", category: "游戏", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.90, green: 0.10, blue: 0.18), colorName: "red"),
        ServicePreset(name: "PlayStation Plus", category: "游戏", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.10, green: 0.25, blue: 0.75), colorName: "indigo"),
        ServicePreset(name: "Xbox Game Pass", category: "游戏", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.15), colorName: "green"),
        // 阅读资讯
        ServicePreset(name: "知乎盐选", category: "阅读资讯", symbol: "bubble.left.fill",
                      brandColor: Color(red: 0.10, green: 0.45, blue: 0.98), colorName: "blue"),
        ServicePreset(name: "微信读书", category: "阅读资讯", symbol: "book.fill",
                      brandColor: Color(red: 0.15, green: 0.65, blue: 0.85), colorName: "teal"),
        ServicePreset(name: "得到", category: "阅读资讯", symbol: "headphones",
                      brandColor: Color(red: 0.98, green: 0.50, blue: 0.15), colorName: "orange"),
        // 健身健康
        ServicePreset(name: "Keep", category: "健身健康", symbol: "figure.run",
                      brandColor: Color(red: 0.35, green: 0.30, blue: 0.85), colorName: "purple"),
        ServicePreset(name: "Apple Fitness+", category: "健身健康", symbol: "heart.fill",
                      brandColor: Color(red: 0.95, green: 0.20, blue: 0.45), colorName: "pink")
    ]
}

// MARK: - 添加订阅（服务库）

struct ServiceLibraryView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @AppStorage("themeColor") private var themeColor: String = "purple"

    @State private var searchText: String = ""
    @State private var selectedCategory: String = "全部"
    @State private var editingPreset: ServicePreset? = nil
    @State private var showingCustom = false
    @Namespace private var chipNamespace

    private var filteredPresets: [ServicePreset] {
        ServiceLibrary.presets.filter { preset in
            let categoryMatch = selectedCategory == "全部" || preset.category == selectedCategory
            let keyword = searchText.trimmingCharacters(in: .whitespaces)
            let searchMatch = keyword.isEmpty || preset.name.localizedCaseInsensitiveContains(keyword)
            return categoryMatch && searchMatch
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
                    Text("让消费，都心中有数。")
                        .font(.title)
                        .fontWeight(.bold)
                        .padding(.top, 2)
                        .entrance(2)
                    categoryBar
                        .entrance(3)
                    serviceCard
                        .entrance(4)
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationBarHidden(true)
            .sheet(item: $editingPreset) { preset in
                SubscriptionEditView(subscription: nil, prefill: preset.prefill) {
                    dismiss()
                }
                .environmentObject(store)
            }
            .sheet(isPresented: $showingCustom) {
                SubscriptionEditView(subscription: nil) {
                    dismiss()
                }
                .environmentObject(store)
            }
        }
    }

    // MARK: 顶部

    private var header: some View {
        ZStack {
            Text("添加订阅")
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
            TextField("搜索服务名称", text: $searchText)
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

    // MARK: 分类胶囊条

    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(ServiceLibrary.categories) { category in
                    categoryChip(category)
                }
            }
            .padding(5)
            .nativeGlass(in: Capsule())
            .padding(.vertical, 2)
        }
        .padding(.horizontal, -16)
        .padding(.leading, 16)
    }

    private func categoryChip(_ category: ServiceCategory) -> some View {
        let selected = selectedCategory == category.name
        return Button(action: {
            withMotionAnimation(Motion.snappy) { selectedCategory = category.name }
        }) {
            HStack(spacing: 7) {
                ZStack {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(category.color)
                    Image(systemName: category.symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 26, height: 26)
                Text(category.name)
                    .font(.subheadline)
                    .fontWeight(selected ? .semibold : .regular)
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background {
                if selected {
                    Capsule().fill(Palette.cardBackground)
                        .shadow(color: Color.black.opacity(0.10), radius: 6, x: 0, y: 2)
                        .matchedGeometryEffect(id: "categoryChip", in: chipNamespace)
                }
            }
        }
        .buttonStyle(PressableButtonStyle(scale: 0.95))
    }

    // MARK: 服务列表

    private var serviceCard: some View {
        VStack(spacing: 0) {
            if filteredPresets.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 28))
                        .foregroundColor(.secondary)
                    Text("没找到这个服务")
                        .font(.headline)
                    Text("换个关键词，或用下面的自定义添加。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
            } else {
                ForEach(Array(filteredPresets.enumerated()), id: \.element.id) { index, preset in
                    serviceRow(preset)
                    if index < filteredPresets.count - 1 {
                        Divider()
                            .padding(.leading, 68)
                    }
                }
            }

            Divider()
                .padding(.leading, 68)

            Button(action: { showingCustom = true }) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(.systemGray5))
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("自定义添加")
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        Text("不在列表里的订阅，自己填")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(.systemGray3))
                }
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle(scale: 0.98))
        }
        .cardStyle(padding: 18)
        .animation(Motion.enabled ? Motion.snappy : nil, value: searchText)
        .animation(Motion.enabled ? Motion.snappy : nil, value: selectedCategory)
    }

    private func serviceRow(_ preset: ServicePreset) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(preset.brandColor)
                Image(systemName: preset.symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 3) {
                Text(preset.name)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Text(preset.category)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button(action: { editingPreset = preset }) {
                Text("添加")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .nativeGlass(in: Capsule(), interactive: true)
            }
            .buttonStyle(PressableButtonStyle())
        }
        .padding(.vertical, 12)
        .transition(.opacity)
    }
}
