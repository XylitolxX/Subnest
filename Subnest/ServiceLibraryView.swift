import SwiftUI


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
        .padding(.horizontal, Design.pagePadding)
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
            Haptics.selection()
            withMotionAnimation(Motion.liquid) { selectedCategory = category.name }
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
        LazyVStack(spacing: 0) {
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
                        .entrance(min(index, 8))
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
        .animation(Motion.enabled ? Motion.liquid : nil, value: searchText)
        .animation(Motion.enabled ? Motion.liquid : nil, value: selectedCategory)
    }

    private func serviceRow(_ preset: ServicePreset) -> some View {
        HStack(spacing: 14) {
            if !preset.iconImage.isEmpty, let uiImage = UIImage(named: preset.iconImage) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(preset.brandColor)
                    Image(systemName: preset.symbol)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 52, height: 52)
            }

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
        .transition(.softFade)
    }
}
