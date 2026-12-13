import SwiftUI
import UIKit

/// 冷启动开屏：柔和浅色渐变背景（与晨光玻璃图标协调），只留图标弹性放大 + 光晕，淡出进主界面。
/// 无标题、无副标题。每次冷启动都播放，动画结束调用 onFinished。
struct LaunchView: View {
    @AppStorage("appIcon") private var appIcon: String = "default"
    @Environment(\.colorScheme) private var colorScheme

    var onFinished: () -> Void

    @State private var started: Bool = false
    @State private var iconScale: CGFloat = 0.6
    @State private var iconOpacity: Double = 0
    @State private var haloScale: CGFloat = 0.7
    @State private var haloOpacity: Double = 0.5
    @State private var screenOpacity: Double = 1
    @State private var haloBreath: CGFloat = 1

    /// 当前所选图标的图片；备用图标读 bundle 里的散文件，读不到回退默认 LaunchIcon
    private var alternateIconImage: UIImage? {
        switch appIcon {
        case "ElegantNest": return UIImage(named: "AppIcon-ElegantNest")
        case "SilkS": return UIImage(named: "AppIcon-SilkS")
        case "MoonWaves": return UIImage(named: "AppIcon-MoonWaves")
        case "Violet": return UIImage(named: "AppIcon-Violet")
        case "Teal": return UIImage(named: "AppIcon-Teal")
        case "Gold": return UIImage(named: "AppIcon-Gold")
        case "Sunset": return UIImage(named: "AppIcon-Sunset")
        default: return nil
        }
    }

    /// 晨光玻璃图标同款柔和渐变：蜜桃 → 薰衣草紫 → 淡蓝；深色模式用压暗版
    private var backgroundColors: [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 0.16, green: 0.13, blue: 0.20),
                Color(red: 0.13, green: 0.14, blue: 0.24),
                Color(red: 0.10, green: 0.13, blue: 0.20)
            ]
        }
        return [
            Color(red: 0.99, green: 0.90, blue: 0.82),
            Color(red: 0.90, green: 0.86, blue: 0.97),
            Color(red: 0.82, green: 0.90, blue: 0.99)
        ]
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ZStack {
                // 图标后方的光晕：同步放大并淡出
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(0.65), Color.white.opacity(0)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 110
                        )
                    )
                    .frame(width: 220, height: 220)
                    .scaleEffect(haloScale * haloBreath)
                    .opacity(haloOpacity)

                iconImage
                    .frame(width: 112, height: 112)
                    .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                    .shadow(color: Color.black.opacity(0.18), radius: 24, x: 0, y: 12)
                    .scaleEffect(iconScale)
                    .opacity(iconOpacity)
            }
        }
        .opacity(screenOpacity)
        .onAppear(perform: playAnimation)
    }

    @ViewBuilder
    private var iconImage: some View {
        if let uiImage = alternateIconImage {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            Image("LaunchIcon")
                .resizable()
                .scaledToFill()
        }
    }

    private func playAnimation() {
        guard !started else { return }
        started = true

        // 图标弹簧弹入（dampingFraction < 1 带来轻微 overshoot 回弹）
        withAnimation(.spring(response: 0.5, dampingFraction: 0.62)) {
            iconScale = 1.0
            iconOpacity = 1
        }
        // 光晕呼吸：停留期间轻微涨缩
        withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
            haloBreath = 1.08
        }
        // 光晕扩散淡出
        withAnimation(.easeOut(duration: 0.8)) {
            haloScale = 1.7
            haloOpacity = 0
        }
        // 短暂停留后整屏淡出，露出下方主界面（总时长约 1.05 秒）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.easeOut(duration: 0.3)) {
                screenOpacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.05) {
            onFinished()
        }
    }
}
