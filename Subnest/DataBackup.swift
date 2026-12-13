import SwiftUI
import UIKit
import UniformTypeIdentifiers

// MARK: - 数据备份（导出 / 导入 JSON）

/// 备份文件格式：App 数据 + 个人信息；也兼容直接导入旧的 subnest.json（纯 AppData）
struct BackupFile: Codable {
    var version: Int = 1
    var exportedAt: Date
    var appData: Store.AppData
    var nickname: String
    var signature: String
    var avatarBase64: String?
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

struct DataBackupView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("signature") private var signature: String = ""
    @AppStorage("avatarVersion") private var avatarVersion: Int = 0

    @State private var shareItem: ShareItem? = nil
    @State private var showingImporter = false
    @State private var pendingBackup: BackupFile? = nil
    @State private var message: String? = nil
    @State private var isError: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("导出备份")
                        .font(.headline)
                    Text("把全部账本、订阅、流水、预算和个人信息打包成一个 JSON 文件，存到文件 App 或发给自己。换手机或重装前先导出一份。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Button(action: exportBackup) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                            Text("导出 JSON 备份")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .nativeGlass(in: Capsule(), interactive: true,
                                     tint: AppTheme.from(themeColor).color)
                    }
                    .buttonStyle(.plain)
                }
                .cardStyle(padding: 18)

                VStack(alignment: .leading, spacing: 12) {
                    Text("导入恢复")
                        .font(.headline)
                    Text("选择之前导出的备份文件恢复。注意：导入会覆盖当前全部数据，覆盖前会再次确认。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Button(action: { showingImporter = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.down")
                            Text("从备份文件导入")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(AppTheme.from(themeColor).color)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .nativeGlass(in: Capsule(), interactive: true)
                    }
                    .buttonStyle(.plain)
                }
                .cardStyle(padding: 18)

                if let message = message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundColor(isError ? .red : .green)
                        .cardStyle(padding: 16)
                }

                Text("说明：全能签签名安装的 App 没有 iCloud 权限，所以用备份文件代替同步。定期导出一份存好，数据就不会丢。")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationTitle("数据备份")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $shareItem) { item in
            ShareSheet(items: [item.url])
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.json, .plainText, .data],
            allowsMultipleSelection: false
        ) { result in
            handleImportFile(result)
        }
        .alert("覆盖当前数据？", isPresented: Binding(
            get: { pendingBackup != nil },
            set: { if !$0 { pendingBackup = nil } }
        )) {
            Button("取消", role: .cancel) { pendingBackup = nil }
            Button("覆盖导入", role: .destructive) { confirmImport() }
        } message: {
            if let backup = pendingBackup {
                Text("备份包含 \(backup.appData.ledgers.count) 个账本、\(backup.appData.subscriptions.count) 份订阅、\(backup.appData.transactions.count) 笔流水。导入后当前数据将被替换，无法撤销。")
            }
        }
    }

    private func exportBackup() {
        message = nil
        let avatarBase64 = (try? Data(contentsOf: AvatarStore.fileURL))?.base64EncodedString()
        let backup = BackupFile(
            exportedAt: Date(),
            appData: store.exportAppData(),
            nickname: nickname,
            signature: signature,
            avatarBase64: avatarBase64
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        do {
            let data = try encoder.encode(backup)
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd-HHmm"
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("subnest-backup-\(formatter.string(from: Date())).json")
            try data.write(to: url, options: [.atomic])
            shareItem = ShareItem(url: url)
        } catch {
            isError = true
            message = "导出失败：\(error.localizedDescription)"
        }
    }

    private func handleImportFile(_ result: Result<[URL], Error>) {
        message = nil
        switch result {
        case .failure(let error):
            isError = true
            message = "选择文件失败：\(error.localizedDescription)"
        case .success(let urls):
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer {
                if accessed { url.stopAccessingSecurityScopedResource() }
            }
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                if let backup = try? decoder.decode(BackupFile.self, from: data) {
                    pendingBackup = backup
                } else if let appData = try? decoder.decode(Store.AppData.self, from: data) {
                    // 兼容直接导入 App 本地存档 subnest.json
                    pendingBackup = BackupFile(
                        exportedAt: Date(),
                        appData: appData,
                        nickname: nickname,
                        signature: signature,
                        avatarBase64: nil
                    )
                } else {
                    isError = true
                    message = "这个文件不是 Subnest 备份，无法导入。"
                }
            } catch {
                isError = true
                message = "读取备份失败：\(error.localizedDescription)"
            }
        }
    }

    private func confirmImport() {
        guard let backup = pendingBackup else { return }
        pendingBackup = nil
        do {
            try store.importAppData(backup.appData)
            nickname = backup.nickname
            signature = backup.signature
            if let avatarBase64 = backup.avatarBase64,
               let data = Data(base64Encoded: avatarBase64) {
                try? data.write(to: AvatarStore.fileURL, options: [.atomic])
                avatarVersion += 1
            }
            isError = false
            message = "恢复完成：\(backup.appData.ledgers.count) 个账本、\(backup.appData.subscriptions.count) 份订阅、\(backup.appData.transactions.count) 笔流水。"
        } catch {
            isError = true
            message = "导入失败：\(error.localizedDescription)"
        }
    }
}

struct ShareItem: Identifiable {
    var id = UUID()
    var url: URL
}

// MARK: - 快捷指令说明

struct ShortcutsHelpView: View {
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @State private var copied: Bool = false

    private let exampleURL = "subnest://add-transaction?amount=12.5&note=午餐&type=expense"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("用快捷指令快速记账")
                        .font(.headline)
                    Text("Subnest 支持 URL Scheme：在快捷指令 App 里加一个「打开 URL」动作，填下面的地址，运行就会打开 Subnest 并预填好流水，确认保存即可。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text(exampleURL)
                        .font(.system(.footnote, design: .monospaced))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.systemGray6))
                        )
                        .textSelection(.enabled)

                    Button(action: copyExample) {
                        HStack(spacing: 8) {
                            Image(systemName: copied ? "checkmark" : "doc.on.doc")
                            Text(copied ? "已复制" : "复制示例 URL")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .nativeGlass(in: Capsule(), interactive: true,
                                     tint: AppTheme.from(themeColor).color)
                    }
                    .buttonStyle(.plain)
                }
                .cardStyle(padding: 18)

                VStack(alignment: .leading, spacing: 10) {
                    Text("参数说明")
                        .font(.headline)
                    parameterRow(name: "amount", desc: "金额，如 12.5（可省略，打开后手填）")
                    parameterRow(name: "note", desc: "备注/商户名，如 午餐（中文直接写即可）")
                    parameterRow(name: "type", desc: "类型：expense 支出 / income 收入 / refund 退款 / transfer 转账，默认支出")
                    Text("截图识别玩法：在快捷指令里先「截取屏幕」或选一张支付截图，用「从图像中提取文本」拿到文字，再用正则匹配金额，最后拼成上面的 URL 打开。App 内流水页也有「截图记账」按钮，选截图即可自动识别金额和商户。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.top, 4)
                }
                .cardStyle(padding: 18)
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationTitle("快捷指令")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func parameterRow(name: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(name)
                .font(.system(.subheadline, design: .monospaced))
                .fontWeight(.semibold)
                .frame(width: 64, alignment: .leading)
            Text(desc)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
        }
    }

    private func copyExample() {
        UIPasteboard.general.string = exampleURL
        copied = true
    }
}
