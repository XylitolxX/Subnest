import SwiftUI

// MARK: - 动效工具（v5）
//
// 统一管理全 App 动效：克制、高级感，以 spring 为主。
// 设置 → 个性化 →「动效」开关（@AppStorage "animationsEnabled"，默认开）
// 关闭后所有自定义动画直接跳到终态，系统 sheet / 导航动画不受影响。

enum Motion {
    /// 动效开关当前状态（供非 View 场景读取，如 Store 数据变更、ButtonStyle）
    static var enabled: Bool {
        UserDefaults.standard.object(forKey: "animationsEnabled") as? Bool ?? true
    }

    /// 通用 spring：卡片入场、列表增删、容器形变
    static var spring: Animation {
        .spring(response: 0.5, dampingFraction: 0.86)
    }

    /// 轻快 spring：选中态滑动、勾选切换
    static var snappy: Animation {
        .spring(response: 0.38, dampingFraction: 0.82)
    }

    /// 按压反馈 spring
    static var press: Animation {
        .spring(response: 0.3, dampingFraction: 0.7)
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
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(Motion.enabled ? Motion.press : nil, value: configuration.isPressed)
    }
}

// MARK: - 卡片入场

/// 首次出现时淡入 + 上移 + 轻微缩放，按 index 依次延迟（stagger）。
/// 只播一次：切页回来、列表滚动复用都不重复；动效关闭时直接显示。
struct EntranceModifier: ViewModifier {
    @AppStorage("animationsEnabled") private var animationsEnabled: Bool = true
    var index: Int
    @State private var shown = false

    func body(content: Content) -> some View {
        let visible = shown || !animationsEnabled
        return content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 18)
            .scaleEffect(visible ? 1 : 0.985)
            .onAppear {
                guard !shown else { return }
                if animationsEnabled {
                    let delay = min(Double(index), 8) * 0.06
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
            .animation(animationsEnabled ? .spring(response: 0.5, dampingFraction: 0.9) : nil,
                       value: value)
    }
}

extension View {
    func numericRoll(_ value: Double) -> some View {
        modifier(NumericRollModifier(value: value))
    }
}
