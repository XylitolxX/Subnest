import SwiftUI

// MARK: - 预置服务库

struct ServicePreset: Identifiable {
    var id: String { name }
    var name: String
    var category: String
    var symbol: String
    /// 品牌色块颜色（无原图标时的回退色块 + SF Symbol）
    var brandColor: Color
    /// 预填到编辑表单的颜色名（Palette 里的名字）
    var colorName: String
    /// 原 App 图标文件名（svc-xxx，ServiceIcons 目录），空表示回退品牌色符号块
    var iconImage: String = ""

    var prefill: SubscriptionPrefill {
        SubscriptionPrefill(name: name, category: category, symbol: symbol, colorName: colorName, iconImage: iconImage)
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
        ServiceCategory(name: "影音视频", symbol: "play.tv.fill", color: .red),
        ServiceCategory(name: "音乐音频", symbol: "music.note", color: .pink),
        ServiceCategory(name: "阅读漫画", symbol: "book.fill", color: .teal),
        ServiceCategory(name: "AI 工具", symbol: "sparkles", color: .purple),
        ServiceCategory(name: "效率工具", symbol: "wrench.and.screwdriver.fill", color: .orange),
        ServiceCategory(name: "云存储", symbol: "cloud.fill", color: .blue),
        ServiceCategory(name: "购物生活", symbol: "cart.fill", color: .orange),
        ServiceCategory(name: "游戏娱乐", symbol: "gamecontroller.fill", color: .indigo),
        ServiceCategory(name: "学习教育", symbol: "graduationcap.fill", color: .blue),
        ServiceCategory(name: "健康健身", symbol: "heart.fill", color: .green),
        ServiceCategory(name: "社交通讯", symbol: "message.fill", color: .teal)
    ]

    static let presets: [ServicePreset] = [
        // 影音视频
        ServicePreset(name: "腾讯视频", category: "影音视频", symbol: "play.tv.fill",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.95), colorName: "blue", iconImage: "svc-tencent-video"),
        ServicePreset(name: "爱奇艺", category: "影音视频", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.10, green: 0.75, blue: 0.35), colorName: "green", iconImage: "svc-iqiyi"),
        ServicePreset(name: "芒果TV", category: "影音视频", symbol: "tv.fill",
                      brandColor: Color(red: 0.98, green: 0.45, blue: 0.10), colorName: "orange", iconImage: "svc-mango-tv"),
        ServicePreset(name: "优酷", category: "影音视频", symbol: "play.circle.fill",
                      brandColor: Color(red: 0.15, green: 0.65, blue: 0.95), colorName: "blue", iconImage: "svc-youku"),
        ServicePreset(name: "哔哩哔哩", category: "影音视频", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.98, green: 0.45, blue: 0.62), colorName: "pink", iconImage: "svc-bilibili"),
        ServicePreset(name: "咪咕视频", category: "影音视频", symbol: "tv.fill",
                      brandColor: Color(red: 0.85, green: 0.15, blue: 0.25), colorName: "red", iconImage: "svc-migu-video"),
        ServicePreset(name: "搜狐视频", category: "影音视频", symbol: "play.tv.fill",
                      brandColor: Color(red: 0.85, green: 0.20, blue: 0.20), colorName: "red", iconImage: "svc-sohu-video"),
        ServicePreset(name: "PPTV", category: "影音视频", symbol: "tv.fill",
                      brandColor: Color(red: 0.15, green: 0.45, blue: 0.90), colorName: "blue", iconImage: "svc-pptv"),
        ServicePreset(name: "Netflix", category: "影音视频", symbol: "film.fill",
                      brandColor: Color(red: 0.75, green: 0.05, blue: 0.10), colorName: "red", iconImage: "svc-netflix"),
        ServicePreset(name: "YouTube Premium", category: "影音视频", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.95, green: 0.10, blue: 0.10), colorName: "red", iconImage: "svc-youtube"),
        ServicePreset(name: "Disney+", category: "影音视频", symbol: "film.fill",
                      brandColor: Color(red: 0.10, green: 0.20, blue: 0.55), colorName: "indigo", iconImage: "svc-disney-plus"),
        ServicePreset(name: "Max", category: "影音视频", symbol: "film.fill",
                      brandColor: Color(red: 0.10, green: 0.10, blue: 0.15), colorName: "black", iconImage: "svc-max"),
        ServicePreset(name: "Hulu", category: "影音视频", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.15, green: 0.85, blue: 0.45), colorName: "green", iconImage: "svc-hulu"),
        ServicePreset(name: "Amazon Prime", category: "影音视频", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.95), colorName: "blue", iconImage: "svc-amazon-prime"),
        ServicePreset(name: "Apple TV+", category: "影音视频", symbol: "apple.logo",
                      brandColor: Color(red: 0.10, green: 0.10, blue: 0.12), colorName: "black", iconImage: "svc-apple-tv"),
        ServicePreset(name: "Paramount+", category: "影音视频", symbol: "film.fill",
                      brandColor: Color(red: 0.10, green: 0.35, blue: 0.95), colorName: "blue", iconImage: "svc-paramount-plus"),
        ServicePreset(name: "Peacock", category: "影音视频", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.10, green: 0.10, blue: 0.12), colorName: "black", iconImage: "svc-peacock"),
        ServicePreset(name: "Crunchyroll", category: "影音视频", symbol: "play.rectangle.fill",
                      brandColor: Color(red: 0.98, green: 0.45, blue: 0.10), colorName: "orange", iconImage: "svc-crunchyroll"),
        // 音乐音频
        ServicePreset(name: "QQ音乐", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.10, green: 0.78, blue: 0.45), colorName: "green", iconImage: "svc-qq-music"),
        ServicePreset(name: "网易云音乐", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.85, green: 0.15, blue: 0.18), colorName: "red", iconImage: "svc-netease-music"),
        ServicePreset(name: "酷狗音乐", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.10, green: 0.45, blue: 0.95), colorName: "blue", iconImage: "svc-kugou-music"),
        ServicePreset(name: "Apple Music", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.95, green: 0.25, blue: 0.38), colorName: "pink", iconImage: "svc-apple-music"),
        ServicePreset(name: "Spotify", category: "音乐音频", symbol: "headphones",
                      brandColor: Color(red: 0.12, green: 0.72, blue: 0.35), colorName: "green", iconImage: "svc-spotify"),
        ServicePreset(name: "酷我音乐", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.95, green: 0.65, blue: 0.10), colorName: "orange", iconImage: "svc-kuwo-music"),
        ServicePreset(name: "咪咕音乐", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.90, green: 0.25, blue: 0.40), colorName: "pink", iconImage: "svc-migu-music"),
        ServicePreset(name: "喜马拉雅", category: "音乐音频", symbol: "headphones",
                      brandColor: Color(red: 0.95, green: 0.35, blue: 0.15), colorName: "orange", iconImage: "svc-ximalaya"),
        ServicePreset(name: "蜻蜓FM", category: "音乐音频", symbol: "radio.fill",
                      brandColor: Color(red: 0.90, green: 0.20, blue: 0.20), colorName: "red", iconImage: "svc-qingting-fm"),
        ServicePreset(name: "荔枝", category: "音乐音频", symbol: "mic.fill",
                      brandColor: Color(red: 0.85, green: 0.25, blue: 0.35), colorName: "pink", iconImage: "svc-lizhi"),
        ServicePreset(name: "TIDAL", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.10, green: 0.10, blue: 0.12), colorName: "black", iconImage: "svc-tidal"),
        ServicePreset(name: "Deezer", category: "音乐音频", symbol: "music.note",
                      brandColor: Color(red: 0.55, green: 0.25, blue: 0.85), colorName: "purple", iconImage: "svc-deezer"),
        ServicePreset(name: "Audible", category: "音乐音频", symbol: "headphones",
                      brandColor: Color(red: 0.95, green: 0.55, blue: 0.15), colorName: "orange", iconImage: "svc-audible"),
        // 阅读漫画
        ServicePreset(name: "微信读书", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.15, green: 0.65, blue: 0.85), colorName: "teal", iconImage: "svc-weread"),
        ServicePreset(name: "知乎盐选", category: "阅读漫画", symbol: "bubble.left.fill",
                      brandColor: Color(red: 0.10, green: 0.45, blue: 0.98), colorName: "blue", iconImage: "svc-zhihu"),
        ServicePreset(name: "番茄小说", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.95, green: 0.35, blue: 0.20), colorName: "orange", iconImage: "svc-fanqie-novel"),
        ServicePreset(name: "起点读书", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.85, green: 0.20, blue: 0.20), colorName: "red", iconImage: "svc-qidian"),
        ServicePreset(name: "掌阅iReader", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.85, green: 0.25, blue: 0.25), colorName: "red", iconImage: "svc-ireader"),
        ServicePreset(name: "哔哩哔哩漫画", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.98, green: 0.55, blue: 0.65), colorName: "pink", iconImage: "svc-bilibili-comic"),
        ServicePreset(name: "腾讯动漫", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.95, green: 0.45, blue: 0.20), colorName: "orange", iconImage: "svc-tencent-comic"),
        ServicePreset(name: "快看漫画", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.98, green: 0.75, blue: 0.15), colorName: "orange", iconImage: ""),
        ServicePreset(name: "Kindle Unlimited", category: "阅读漫画", symbol: "book.fill",
                      brandColor: Color(red: 0.15, green: 0.55, blue: 0.75), colorName: "teal", iconImage: "svc-kindle"),
        // AI 工具
        ServicePreset(name: "ChatGPT Plus", category: "AI 工具", symbol: "sparkles",
                      brandColor: Color(red: 0.08, green: 0.55, blue: 0.48), colorName: "teal", iconImage: "svc-chatgpt"),
        ServicePreset(name: "Claude", category: "AI 工具", symbol: "sparkles",
                      brandColor: Color(red: 0.85, green: 0.50, blue: 0.35), colorName: "orange", iconImage: "svc-claude"),
        ServicePreset(name: "Gemini", category: "AI 工具", symbol: "sparkles",
                      brandColor: Color(red: 0.30, green: 0.50, blue: 0.95), colorName: "blue", iconImage: "svc-gemini"),
        ServicePreset(name: "Perplexity", category: "AI 工具", symbol: "magnifyingglass",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.60), colorName: "teal", iconImage: "svc-perplexity"),
        ServicePreset(name: "GitHub Copilot", category: "AI 工具", symbol: "chevron.left.forwardslash.chevron.right",
                      brandColor: Color(red: 0.15, green: 0.15, blue: 0.17), colorName: "black", iconImage: "svc-github"),
        ServicePreset(name: "Midjourney", category: "AI 工具", symbol: "photo.fill",
                      brandColor: Color(red: 0.15, green: 0.15, blue: 0.20), colorName: "black", iconImage: ""),
        ServicePreset(name: "Grammarly", category: "AI 工具", symbol: "textformat",
                      brandColor: Color(red: 0.10, green: 0.70, blue: 0.40), colorName: "green", iconImage: "svc-grammarly"),
        // 效率工具
        ServicePreset(name: "WPS会员", category: "效率工具", symbol: "doc.text.fill",
                      brandColor: Color(red: 0.92, green: 0.25, blue: 0.20), colorName: "red", iconImage: "svc-wps"),
        ServicePreset(name: "Microsoft 365", category: "效率工具", symbol: "doc.text.fill",
                      brandColor: Color(red: 0.85, green: 0.30, blue: 0.20), colorName: "red", iconImage: "svc-microsoft-365"),
        ServicePreset(name: "Notion", category: "效率工具", symbol: "note.text",
                      brandColor: Color(red: 0.15, green: 0.15, blue: 0.17), colorName: "black", iconImage: "svc-notion"),
        ServicePreset(name: "飞书", category: "效率工具", symbol: "message.fill",
                      brandColor: Color(red: 0.20, green: 0.55, blue: 0.95), colorName: "blue", iconImage: "svc-feishu"),
        ServicePreset(name: "钉钉", category: "效率工具", symbol: "message.fill",
                      brandColor: Color(red: 0.15, green: 0.50, blue: 0.98), colorName: "blue", iconImage: "svc-dingtalk"),
        ServicePreset(name: "石墨文档", category: "效率工具", symbol: "doc.text.fill",
                      brandColor: Color(red: 0.20, green: 0.20, blue: 0.22), colorName: "black", iconImage: "svc-shimo"),
        ServicePreset(name: "语雀", category: "效率工具", symbol: "note.text",
                      brandColor: Color(red: 0.15, green: 0.75, blue: 0.45), colorName: "green", iconImage: "svc-yuque"),
        ServicePreset(name: "印象笔记", category: "效率工具", symbol: "leaf.fill",
                      brandColor: Color(red: 0.15, green: 0.70, blue: 0.40), colorName: "green", iconImage: "svc-evernote"),
        ServicePreset(name: "有道云笔记", category: "效率工具", symbol: "note.text",
                      brandColor: Color(red: 0.25, green: 0.55, blue: 0.95), colorName: "blue", iconImage: "svc-youdao-note"),
        ServicePreset(name: "滴答清单", category: "效率工具", symbol: "checkmark.circle.fill",
                      brandColor: Color(red: 0.25, green: 0.55, blue: 0.95), colorName: "blue", iconImage: "svc-ticktick"),
        ServicePreset(name: "Todoist", category: "效率工具", symbol: "checkmark.circle.fill",
                      brandColor: Color(red: 0.90, green: 0.30, blue: 0.25), colorName: "red", iconImage: "svc-todoist"),
        ServicePreset(name: "迅雷", category: "效率工具", symbol: "bolt.fill",
                      brandColor: Color(red: 0.15, green: 0.55, blue: 0.95), colorName: "blue", iconImage: "svc-xunlei"),
        ServicePreset(name: "夸克", category: "效率工具", symbol: "globe",
                      brandColor: Color(red: 0.30, green: 0.35, blue: 0.95), colorName: "indigo", iconImage: "svc-quark-browser"),
        ServicePreset(name: "UC浏览器", category: "效率工具", symbol: "globe",
                      brandColor: Color(red: 0.98, green: 0.50, blue: 0.10), colorName: "orange", iconImage: "svc-uc-browser"),
        ServicePreset(name: "Canva", category: "效率工具", symbol: "paintbrush.fill",
                      brandColor: Color(red: 0.45, green: 0.35, blue: 0.95), colorName: "purple", iconImage: "svc-canva"),
        ServicePreset(name: "Figma", category: "效率工具", symbol: "paintbrush.fill",
                      brandColor: Color(red: 0.15, green: 0.15, blue: 0.17), colorName: "black", iconImage: "svc-figma"),
        ServicePreset(name: "Adobe Creative Cloud", category: "效率工具", symbol: "paintbrush.fill",
                      brandColor: Color(red: 0.85, green: 0.10, blue: 0.15), colorName: "red", iconImage: ""),
        ServicePreset(name: "1Password", category: "效率工具", symbol: "lock.fill",
                      brandColor: Color(red: 0.15, green: 0.45, blue: 0.95), colorName: "blue", iconImage: "svc-1password"),
        ServicePreset(name: "NordVPN", category: "效率工具", symbol: "lock.shield.fill",
                      brandColor: Color(red: 0.15, green: 0.35, blue: 0.85), colorName: "indigo", iconImage: "svc-nordvpn"),
        // 云存储
        ServicePreset(name: "iCloud+", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.20, green: 0.55, blue: 0.98), colorName: "blue", iconImage: ""),
        ServicePreset(name: "百度网盘", category: "云存储", symbol: "externaldrive.fill",
                      brandColor: Color(red: 0.20, green: 0.45, blue: 0.98), colorName: "blue", iconImage: "svc-baidu-netdisk"),
        ServicePreset(name: "夸克网盘", category: "云存储", symbol: "externaldrive.fill",
                      brandColor: Color(red: 0.35, green: 0.30, blue: 0.95), colorName: "indigo", iconImage: "svc-quark"),
        ServicePreset(name: "阿里云盘", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.45, green: 0.35, blue: 0.98), colorName: "purple", iconImage: "svc-aliyun-drive"),
        ServicePreset(name: "115网盘", category: "云存储", symbol: "externaldrive.fill",
                      brandColor: Color(red: 0.10, green: 0.45, blue: 0.85), colorName: "blue", iconImage: "svc-115-netdisk"),
        ServicePreset(name: "天翼云盘", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.15, green: 0.60, blue: 0.95), colorName: "blue", iconImage: "svc-tianyi-cloud"),
        ServicePreset(name: "移动云盘", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.90), colorName: "blue", iconImage: "svc-mobile-cloud"),
        ServicePreset(name: "Google One", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.25, green: 0.55, blue: 0.95), colorName: "blue", iconImage: "svc-google-one"),
        ServicePreset(name: "Dropbox", category: "云存储", symbol: "externaldrive.fill",
                      brandColor: Color(red: 0.10, green: 0.40, blue: 0.95), colorName: "blue", iconImage: "svc-dropbox"),
        ServicePreset(name: "OneDrive", category: "云存储", symbol: "cloud.fill",
                      brandColor: Color(red: 0.15, green: 0.50, blue: 0.95), colorName: "blue", iconImage: "svc-onedrive"),
        // 购物生活
        ServicePreset(name: "88VIP", category: "购物生活", symbol: "crown.fill",
                      brandColor: Color(red: 0.85, green: 0.55, blue: 0.15), colorName: "orange", iconImage: "svc-taobao"),
        ServicePreset(name: "京东PLUS", category: "购物生活", symbol: "bag.fill",
                      brandColor: Color(red: 0.90, green: 0.15, blue: 0.20), colorName: "red", iconImage: "svc-jd"),
        ServicePreset(name: "美团会员", category: "购物生活", symbol: "ticket.fill",
                      brandColor: Color(red: 0.98, green: 0.75, blue: 0.10), colorName: "orange", iconImage: "svc-meituan"),
        ServicePreset(name: "饿了么会员", category: "购物生活", symbol: "fork.knife",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.98), colorName: "blue", iconImage: "svc-eleme"),
        ServicePreset(name: "山姆会员", category: "购物生活", symbol: "cart.fill",
                      brandColor: Color(red: 0.10, green: 0.30, blue: 0.60), colorName: "indigo", iconImage: "svc-sams-club"),
        ServicePreset(name: "盒马", category: "购物生活", symbol: "cart.fill",
                      brandColor: Color(red: 0.15, green: 0.65, blue: 0.85), colorName: "teal", iconImage: "svc-hema"),
        ServicePreset(name: "叮咚买菜", category: "购物生活", symbol: "cart.fill",
                      brandColor: Color(red: 0.20, green: 0.75, blue: 0.35), colorName: "green", iconImage: "svc-dingdong"),
        ServicePreset(name: "网易严选", category: "购物生活", symbol: "bag.fill",
                      brandColor: Color(red: 0.75, green: 0.55, blue: 0.35), colorName: "orange", iconImage: "svc-yanxuan"),
        ServicePreset(name: "苏宁易购", category: "购物生活", symbol: "bag.fill",
                      brandColor: Color(red: 0.98, green: 0.60, blue: 0.10), colorName: "orange", iconImage: "svc-suning"),
        // 游戏娱乐
        ServicePreset(name: "王者荣耀", category: "游戏娱乐", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.85, green: 0.65, blue: 0.20), colorName: "orange", iconImage: "svc-honor-of-kings"),
        ServicePreset(name: "和平精英", category: "游戏娱乐", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.35, green: 0.45, blue: 0.25), colorName: "green", iconImage: "svc-peacekeeper-elite"),
        ServicePreset(name: "原神", category: "游戏娱乐", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.95, green: 0.85, blue: 0.65), colorName: "orange", iconImage: "svc-genshin"),
        ServicePreset(name: "Nintendo Switch Online", category: "游戏娱乐", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.90, green: 0.10, blue: 0.18), colorName: "red", iconImage: "svc-nintendo-switch-online"),
        ServicePreset(name: "PlayStation Plus", category: "游戏娱乐", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.10, green: 0.25, blue: 0.75), colorName: "indigo", iconImage: "svc-playstation"),
        ServicePreset(name: "Xbox Game Pass", category: "游戏娱乐", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.10, green: 0.55, blue: 0.15), colorName: "green", iconImage: "svc-xbox"),
        ServicePreset(name: "网易云游戏", category: "游戏娱乐", symbol: "gamecontroller.fill",
                      brandColor: Color(red: 0.85, green: 0.20, blue: 0.20), colorName: "red", iconImage: "svc-netease-cloud-game"),
        ServicePreset(name: "Twitch", category: "游戏娱乐", symbol: "video.fill",
                      brandColor: Color(red: 0.55, green: 0.30, blue: 0.95), colorName: "purple", iconImage: "svc-twitch"),
        // 学习教育
        ServicePreset(name: "Duolingo", category: "学习教育", symbol: "graduationcap.fill",
                      brandColor: Color(red: 0.35, green: 0.80, blue: 0.20), colorName: "green", iconImage: "svc-duolingo"),
        ServicePreset(name: "得到", category: "学习教育", symbol: "headphones",
                      brandColor: Color(red: 0.98, green: 0.50, blue: 0.15), colorName: "orange", iconImage: "svc-dedao"),
        ServicePreset(name: "扇贝单词", category: "学习教育", symbol: "graduationcap.fill",
                      brandColor: Color(red: 0.20, green: 0.75, blue: 0.65), colorName: "teal", iconImage: "svc-shanbei"),
        ServicePreset(name: "百词斩", category: "学习教育", symbol: "graduationcap.fill",
                      brandColor: Color(red: 0.15, green: 0.45, blue: 0.90), colorName: "blue", iconImage: "svc-baicizhan"),
        ServicePreset(name: "Coursera", category: "学习教育", symbol: "graduationcap.fill",
                      brandColor: Color(red: 0.10, green: 0.35, blue: 0.85), colorName: "blue", iconImage: "svc-coursera"),
        ServicePreset(name: "百度文库", category: "学习教育", symbol: "doc.text.fill",
                      brandColor: Color(red: 0.15, green: 0.65, blue: 0.45), colorName: "green", iconImage: "svc-baidu-wenku"),
        // 健康健身
        ServicePreset(name: "Keep", category: "健康健身", symbol: "figure.run",
                      brandColor: Color(red: 0.35, green: 0.30, blue: 0.85), colorName: "purple", iconImage: "svc-keep"),
        ServicePreset(name: "Apple Fitness+", category: "健康健身", symbol: "heart.fill",
                      brandColor: Color(red: 0.95, green: 0.20, blue: 0.45), colorName: "pink", iconImage: "svc-apple-fitness"),
        ServicePreset(name: "Strava", category: "健康健身", symbol: "figure.run",
                      brandColor: Color(red: 0.98, green: 0.40, blue: 0.15), colorName: "orange", iconImage: "svc-strava"),
        ServicePreset(name: "Headspace", category: "健康健身", symbol: "heart.fill",
                      brandColor: Color(red: 0.98, green: 0.55, blue: 0.20), colorName: "orange", iconImage: "svc-headspace"),
        ServicePreset(name: "Calm", category: "健康健身", symbol: "moon.fill",
                      brandColor: Color(red: 0.25, green: 0.45, blue: 0.90), colorName: "blue", iconImage: "svc-calm"),
        // 社交通讯
        ServicePreset(name: "Telegram", category: "社交通讯", symbol: "paperplane.fill",
                      brandColor: Color(red: 0.15, green: 0.60, blue: 0.95), colorName: "blue", iconImage: "svc-telegram"),
        ServicePreset(name: "Discord", category: "社交通讯", symbol: "message.fill",
                      brandColor: Color(red: 0.35, green: 0.40, blue: 0.95), colorName: "indigo", iconImage: "svc-discord"),
        ServicePreset(name: "X", category: "社交通讯", symbol: "message.fill",
                      brandColor: Color(red: 0.10, green: 0.10, blue: 0.12), colorName: "black", iconImage: "svc-x"),
        ServicePreset(name: "LinkedIn", category: "社交通讯", symbol: "briefcase.fill",
                      brandColor: Color(red: 0.10, green: 0.40, blue: 0.75), colorName: "blue", iconImage: "svc-linkedin")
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
        .transition(.opacity)
    }
}
