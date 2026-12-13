import SwiftUI


// MARK: - 底栏样式选择页

struct DockStylePickerView: View {
    @AppStorage("tabBarStyle") private var tabBarStyle: String = "original"
    @AppStorage("themeColor") private var themeColor: String = "purple"

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("选一种底部 Dock 样式，点按立即生效。原有样式是系统原生液态玻璃底栏，其余四种为原生液态玻璃悬浮 Dock。")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(DockStyle.allCases) { style in
                        styleCard(style)
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 110)
        }
        .pageBackground()
        .navigationTitle("底栏样式")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func styleCard(_ style: DockStyle) -> some View {
        let selected = DockStyle.from(tabBarStyle) == style
        return Button(action: {
            withMotionAnimation(Motion.snappy) {
                tabBarStyle = style.rawValue
            }
        }) {
            VStack(alignment: .leading, spacing: 12) {
                preview(for: style)
                    .frame(height: 46)
                    .frame(maxWidth: .infinity)
                HStack(spacing: 5) {
                    Text(style.label)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    Spacer()
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppTheme.from(themeColor).color)
                            .transition(.softFade)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Palette.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(selected ? AppTheme.from(themeColor).color : Color.clear, lineWidth: 2.5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: 缩略预览（迷你玻璃 Dock：nativeGlass 容器 + 圆点，预览本身带液态玻璃感）

    @ViewBuilder
    private func preview(for style: DockStyle) -> some View {
        Group {
            switch style {
            case .original:
                previewCapsule(dots: 4, highlightedFirst: true)
            case .split:
                HStack(spacing: 8) {
                    previewCapsule(dots: 3, highlightedFirst: true)
                    Circle()
                        .fill(Color.secondary)
                        .frame(width: 9, height: 9)
                        .frame(width: 40, height: 40)
                        .nativeGlass(in: Circle())
                }
            case .track:
                ZStack {
                    Capsule()
                        .fill(Color.primary.opacity(0.16))
                        .frame(height: 3)
                        .padding(.horizontal, 22)
                        .offset(y: 10)
                    HStack {
                        ForEach(0..<4, id: \.self) { index in
                            VStack(spacing: 5) {
                                Circle()
                                    .fill(index == 0 ? Color.primary : Color.secondary)
                                    .frame(width: 10, height: 10)
                                Circle()
                                    .fill(index == 0 ? Color.primary : Color.clear)
                                    .frame(width: 5, height: 5)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 8)
                }
                .frame(height: 42)
                .nativeGlass(in: Capsule())
            case .capsule:
                HStack {
                    Spacer()
                    previewCapsule(dots: 4, highlightedFirst: true)
                        .frame(width: 118)
                    Spacer()
                }
            case .twin:
                HStack(spacing: 8) {
                    previewCapsule(dots: 2, highlightedFirst: true)
                    previewCapsule(dots: 2, highlightedFirst: false)
                }
            }
        }
        .glassContainer(spacing: 8)
    }

    private func previewCapsule(dots: Int, highlightedFirst: Bool) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<dots, id: \.self) { index in
                ZStack {
                    if highlightedFirst && index == 0 {
                        Capsule()
                            .fill(Color.primary.opacity(0.12))
                    }
                    Circle()
                        .fill(highlightedFirst && index == 0 ? Color.primary : Color.secondary)
                        .frame(width: 10, height: 10)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 32)
            }
        }
        .padding(5)
        .nativeGlass(in: Capsule())
    }
}
