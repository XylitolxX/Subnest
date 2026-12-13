import SwiftUI
import UIKit

/// 冷启动开屏：当前应用图标弹簧弹入 + 光晕扩散 + 标题上移淡入，停留后整屏淡出。
/// 每次冷启动都播放，动画结束调用 onFinished。
struct LaunchView: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("appIcon") private var appIcon: String = "default"

    var onFinished: () -> Void

    @State private var started: Bool = false
    @State private var iconScale: CGFloat = 0.55
    @State private var iconOpacity: Double = 0
    @State private var haloScale: CGFloat = 0.7
    @State private var haloOpacity: Double = 0.45
    @State private var titleOffset: CGFloat = 16
    @State private var titleOpacity: Double = 0
    @State private var subtitleOffset: CGFloat = 12
    @State private var subtitleOpacity: Double = 0
    @State private var screenOpacity: Double = 1

    private var theme: AppTheme { AppTheme.from(themeColor) }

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

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [theme.gradientColors[0], theme.gradientColors[1]],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    // 图标后方的光晕：同步放大并淡出
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white.opacity(0.55), Color.white.opacity(0)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 110
                            )
                        )
                        .frame(width: 220, height: 220)
                        .scaleEffect(haloScale)
                        .opacity(haloOpacity)

                    iconImage
                        .frame(width: 112, height: 112)
                        .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                        .shadow(color: Color.black.opacity(0.28), radius: 24, x: 0, y: 12)
                        .scaleEffect(iconScale)
                        .opacity(iconOpacity)
                }

                Text("Subnest")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 28)
                    .offset(y: titleOffset)
                    .opacity(titleOpacity)

                Text("订阅与流水，一窝收好")
                    .font(.system(size: 15))
                    .foregroundColor(Color.white.opacity(0.85))
                    .padding(.top, 8)
                    .offset(y: subtitleOffset)
                    .opacity(subtitleOpacity)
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
        withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
            iconScale = 1.0
            iconOpacity = 1
        }
        // 光晕扩散淡出
        withAnimation(.easeOut(duration: 0.9)) {
            haloScale = 1.7
            haloOpacity = 0
        }
        // 标题、副标题依次上移淡入
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.4)) {
                titleOffset = 0
                titleOpacity = 1
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeOut(duration: 0.4)) {
                subtitleOffset = 0
                subtitleOpacity = 1
            }
        }
        // 停留约 0.5 秒后整屏淡出，露出下方主界面
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
            withAnimation(.easeOut(duration: 0.35)) {
                screenOpacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.35) {
            onFinished()
        }
    }
}
