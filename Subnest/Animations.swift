import SwiftUI
import UIKit
import Combine

// MARK: - 动效工具
//
// 统一动效语言（v10）：渐进渐出为主——淡入淡出 + 轻微缩放 + 模糊过渡，
// spring 柔和带呼吸感，少用生硬位移。所有曲线集中在此，改一处全生效。
// 设置 → 个性化 →「动效」开关（@AppStorage "animationsEnabled"，默认开）
// 关闭后所有自定义动画直接跳到终态，系统 sheet / 导航动画不受影响。

enum Motion {
    /// 动效开关当前状态（供非 View 场景读取，如 Store 数据变更、ButtonStyle）
    static var enabled: Bool {
        UserDefaults.standard.object(forKey: "animationsEnabled") as? Bool ?? true
    }

    /// 通用 spring：卡片入场、列表增删、容器形变
    static var spring: Animation {
        .spring(response: 0.58, dampingFraction: 0.86)
    }

    /// 轻快 spring：选中态滑动、勾选切换
    static var snappy: Animation {
        .spring(response: 0.45, dampingFraction: 0.85)
    }

    /// 按压反馈 spring（低阻尼，松开带一点回弹）
    static var press: Animation {
        .spring(response: 0.35, dampingFraction: 0.62)
    }

    /// 液态滑动 spring：Dock 高亮、分类胶囊等，低阻尼带轻微过冲
    static var liquid: Animation {
        .spring(response: 0.52, dampingFraction: 0.78)
    }
}

// MARK: - 触感反馈

/// 关键操作触感：切页签轻触、勾选、删除、保存成功。
/// 跟随动效开关，关动效时一并关闭。
enum Haptics {
    static func light() {
        guard Motion.enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard Motion.enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func selection() {
        guard Motion.enabled else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        guard Motion.enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

// MARK: - 滚动联动

/// 全局滚动状态：各页上报滚动偏移，驱动自绘 Dock 自动收窄/恢复。
/// 只在 compact 状态翻转时发布，滚动过程本身不触发重绘（节流）。
final class MotionScroll: ObservableObject {
    static let shared = MotionScroll()

    /// Dock 是否收窄（向下滚动中为 true，停滚/上滚/回顶部恢复）
    @Published private(set) var dockCompact: Bool = false

    private var lastOffset: CGFloat = 0
    private var accumulated: CGFloat = 0
    private var idleWorkItem: DispatchWorkItem? = nil

    /// offset 为已滚动距离（顶部为 0，向下滚变大）
    func report(offset: CGFloat) {
        guard Motion.enabled else {
            if dockCompact { dockCompact = false }
            return
        }
        let delta = offset - lastOffset
        lastOffset = offset
        // 方向变化时重置累计，避免来回抖动误触发
        if (delta > 0) != (accumulated > 0) {
            accumulated = 0
        }
        accumulated += delta

        if offset < 30 {
            setCompact(false)
        } else if accumulated > 36 {
            setCompact(true)
            accumulated = 0
        } else if accumulated < -24 {
            setCompact(false)
            accumulated = 0
        }

        // 停滚约 0.9 秒后自动恢复完整 Dock
        idleWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.setCompact(false)
        }
        idleWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9, execute: work)
    }

    private func setCompact(_ value: Bool) {
        guard dockCompact != value else { return }
        withAnimation(Motion.liquid) {
            dockCompact = value
        }
    }
}

/// 滚动偏移 PreferenceKey：页面头部视图用 GeometryReader 上报自身 minY
struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

extension View {
    /// 在滚动容器内的头部视图上调用：上报滚动偏移并返回 0...1 收缩进度绑定。
    /// coordinateSpaceName 需与滚动容器 .coordinateSpace(name:) 一致。
    func trackScroll(coordinateSpaceName: String,
                     progress: Binding<CGFloat>) -> some View {
        self
            .background(
                GeometryReader { geo in
                    Color.clear.preference(
                        key: ScrollOffsetKey.self,
                        value: geo.frame(in: .named(coordinateSpaceName)).minY
                    )
                }
            )
            .onPreferenceChange(ScrollOffsetKey.self) { minY in
                let offset = max(0, -minY)
                let newProgress = min(max(offset / 110, 0), 1)
                if abs(newProgress - progress.wrappedValue) > 0.01 {
                    progress.wrappedValue = newProgress
                }
                MotionScroll.shared.report(offset: offset)
            }
    }

    /// 大标题随滚动收缩：缩放 + 淡出 + 轻微上移，progress 0...1
    func headerShrink(progress: CGFloat) -> some View {
        let p = Motion.enabled ? progress : 0
        return self
            .scaleEffect(1 - 0.05 * p, anchor: .leading)
            .opacity(1 - 0.35 * p)
            .blur(radius: 1.5 * p)
            .offset(y: -4 * p)
    }
}

// MARK: - 空状态呼吸

/// 空状态图标轻微浮动呼吸：幅度小、周期慢；动效关闭时静止
struct BreathingModifier: ViewModifier {
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true
    @State private var floating = false

    func body(content: Content) -> some View {
        content
            .offset(y: floating ? -4 : 4)
            .scaleEffect(floating ? 1.03 : 1)
            .onAppear {
                guard animationsEnabled, !floating else { return }
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                    floating = true
                }
            }
    }
}

extension View {
    func breathing() -> some View {
        modifier(BreathingModifier())
    }
}

/// 带动画执行变更；动效关闭时直接执行
@discardableResult
func withMotionAnimation<Result>(_ animation: Animation = Motion.spring,
                                _ body: () throws -> Result) rethrows -> Result {
    if Motion.enabled {
        return try withAnimation(animation, body)
    }
    return try body()
}

// MARK: - 按压反馈

/// 主要按钮统一按压反馈：按下轻微缩放 + 透明度变化
struct PressableButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .brightness(configuration.isPressed ? -0.03 : 0)
            .shadow(color: Color.black.opacity(configuration.isPressed ? 0.04 : 0.10),
                    radius: configuration.isPressed ? 3 : 9,
                    x: 0, y: configuration.isPressed ? 1 : 4)
            .offset(y: configuration.isPressed ? 1 : 0)
            .animation(Motion.enabled ? Motion.press : nil, value: configuration.isPressed)
    }
}

// MARK: - 卡片入场

/// 首次出现时渐进渐出：淡入 + 微缩放 + 模糊消散，按 index 依次延迟（stagger）。
/// 只播一次：切页回来、列表滚动复用都不重复；动效关闭时直接显示。
struct EntranceModifier: ViewModifier {
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true
    var index: Int
    @State private var shown = false

    func body(content: Content) -> some View {
        let visible = shown || !animationsEnabled
        return content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 10)
            .scaleEffect(visible ? 1 : 0.97)
            .blur(radius: visible ? 0 : 6)
            .onAppear {
                guard !shown else { return }
                if animationsEnabled {
                    let delay = min(Double(index), 10) * 0.09
                    withAnimation(Motion.spring.delay(delay)) {
                        shown = true
                    }
                } else {
                    shown = true
                }
            }
    }
}

extension View {
    /// 卡片/列表行入场动画，index 越大出现越晚
    func entrance(_ index: Int) -> some View {
        modifier(EntranceModifier(index: index))
    }
}

// MARK: - 金额数字滚动

/// 金额等大数字变化时逐位滚动过渡（切月、切范围、记账后自动生效）
struct NumericRollModifier: ViewModifier {
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true
    var value: Double

    func body(content: Content) -> some View {
        content
            .contentTransition(.numericText(value: value))
            .animation(animationsEnabled ? .spring(response: 0.6, dampingFraction: 0.88) : nil,
                       value: value)
    }
}

extension View {
    func numericRoll(_ value: Double) -> some View {
        modifier(NumericRollModifier(value: value))
    }
}

// MARK: - 渐进渐出过渡

/// 模糊过渡修饰器：配合 opacity/scale 做柔和的渐进渐出
struct BlurModifier: ViewModifier {
    var radius: CGFloat
    func body(content: Content) -> some View {
        content.blur(radius: radius)
    }
}

extension AnyTransition {
    /// 统一的渐进渐出：淡入淡出 + 微缩放 + 模糊，列表增删/重排/弹窗内容共用
    static var softFade: AnyTransition {
        .opacity
            .combined(with: .scale(scale: 0.97))
            .combined(with: .modifier(active: BlurModifier(radius: 5),
                                      identity: BlurModifier(radius: 0)))
    }
}
