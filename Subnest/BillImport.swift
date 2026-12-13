import SwiftUI
import UIKit
import UniformTypeIdentifiers

// MARK: - CSV 账单导入解析

/// 解析出的待导入流水草稿
struct ImportedDraft: Identifiable {
    var id = UUID()
    var date: Date
    var amount: Double
    var type: TxType
    var category: String
    var note: String
    var selected: Bool = true
}

enum CSVImportError: LocalizedError {
    case unreadable
    case noHeader
    case noRows

    var errorDescription: String? {
        switch self {
        case .unreadable:
            return "文件读不出来，请确认选的是账单 CSV 文件。"
        case .noHeader:
            return "没找到表头行。需要包含「日期/时间」和「金额」列的 CSV（支付宝/微信导出的账单都可以）。"
        case .noRows:
            return "表头找到了，但没有解析出任何流水行，请检查文件内容。"
        }
    }
}

enum CSVBillParser {

    /// 入口：原始字节 → 草稿列表。自动处理 UTF-8 / GB18030 编码。
    static func parse(data: Data) throws -> [ImportedDraft] {
        guard let text = decode(data) else { throw CSVImportError.unreadable }
        let rows = tokenize(text)
        guard let header = findHeader(in: rows) else { throw CSVImportError.noHeader }

        var drafts: [ImportedDraft] = []
        for row in rows[(header.index + 1)...] {
            if let draft = parseRow(row, columns: header.columns) {
                drafts.append(draft)
            }
        }
        guard !drafts.isEmpty else { throw CSVImportError.noRows }
        return drafts.sorted { $0.date > $1.date }
    }

    // MARK: 编码

    private static func decode(_ data: Data) -> String? {
        var bytes = data
        // 去掉 UTF-8 BOM
        if bytes.count >= 3, bytes[0] == 0xEF, bytes[1] == 0xBB, bytes[2] == 0xBF {
            bytes = bytes.dropFirst(3)
        }
        if let utf8 = String(data: bytes, encoding: .utf8) {
            return utf8
        }
        // GB18030（支付宝/微信导出常见）：0x80000632 是 GB_18030_2000 的 NSString 编码值
        let gb18030 = String.Encoding(rawValue: 0x80000632)
        if let gb = String(data: bytes, encoding: gb18030) {
            return gb
        }
        // 最后兜底：有损 UTF-8，至少能把数字和日期读出来
        return String(decoding: bytes, as: UTF8.self)
    }

    // MARK: 分词（引号、逗号/分号/制表符分隔、CRLF）

    private static func tokenize(_ text: String) -> [[String]] {
        // 用前几行判断分隔符：取出现最多的候选
        let sample = String(text.prefix(4000))
        let candidates: [Character] = [",", "\t", ";"]
        let delimiter = candidates.max(by: { a, b in
            sample.filter { $0 == a }.count < sample.filter { $0 == b }.count
        }) ?? ","

        var rows: [[String]] = []
        var row: [String] = []
        var field = ""
        var inQuotes = false
        var iterator = text.makeIterator()
        var pending: Character? = iterator.next()

        while let char = pending {
            pending = iterator.next()
            if inQuotes {
                if char == "\"" {
                    if pending == "\"" {
                        field.append("\"")
                        pending = iterator.next()
                    } else {
                        inQuotes = false
                    }
                } else {
                    field.append(char)
                }
            } else if char == "\"" && field.isEmpty {
                inQuotes = true
            } else if char == delimiter {
                row.append(field)
                field = ""
            } else if char == "\n" || char == "\r" || char == "\r\n" {
                // 注意：Swift 按字素簇迭代，CRLF 是一个 Character "\r\n"，必须单独匹配
                if char == "\r" && pending == "\n" {
                    pending = iterator.next()
                }
                row.append(field)
                field = ""
                if row.contains(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
                    rows.append(row)
                }
                row = []
            } else {
                field.append(char)
            }
        }
        if !field.isEmpty || !row.isEmpty {
            row.append(field)
            if row.contains(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
                rows.append(row)
            }
        }
        return rows
    }

    // MARK: 表头识别

    private struct Columns {
        var date: Int
        var amount: Int
        var type: Int?
        var note: Int?
        var counterparty: Int?
        var category: Int?
    }

    private static func findHeader(in rows: [[String]]) -> (index: Int, columns: Columns)? {
        let dateKeys = ["日期", "时间", "date", "time"]
        let amountKeys = ["金额", "amount", "money"]
        // 只在前 40 行里找，跳过支付宝/微信文件头部的说明行
        for (index, row) in rows.prefix(40).enumerated() {
            let cells = row.map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
            guard let dateCol = cells.firstIndex(where: { cell in dateKeys.contains(where: { cell.contains($0) }) }),
                  let amountCol = cells.firstIndex(where: { cell in amountKeys.contains(where: { cell.contains($0) }) }),
                  dateCol != amountCol else {
                continue
            }
            func find(_ keys: [String]) -> Int? {
                cells.firstIndex(where: { cell in keys.contains(where: { cell.contains($0) }) })
            }
            let columns = Columns(
                date: dateCol,
                amount: amountCol,
                type: find(["收/支", "收支", "交易类型", "类型", "type"]),
                note: find(["商品说明", "商品", "备注", "摘要", "说明", "商户", "note", "description"]),
                counterparty: find(["交易对方", "对方", "counterparty"]),
                category: find(["交易分类", "分类", "类别", "category"])
            )
            return (index, columns)
        }
        return nil
    }

    // MARK: 行解析

    private static func parseRow(_ row: [String], columns: Columns) -> ImportedDraft? {
        func cell(_ index: Int?) -> String {
            guard let index = index, index >= 0, index < row.count else { return "" }
            return row[index].trimmingCharacters(in: .whitespaces)
        }

        guard let date = parseDate(cell(columns.date)) else { return nil }
        guard let rawAmount = parseAmount(cell(columns.amount)), rawAmount != 0 else { return nil }

        let typeText = cell(columns.type)
        // 支付宝「不计收支」是余额宝转入等内部划转，跳过避免重复记账
        if typeText.contains("不计") { return nil }

        let type: TxType
        if typeText.contains("退款") || typeText.contains("退货") {
            type = .refund
        } else if typeText.contains("收入") || typeText.contains("收款") || typeText.contains("转入") {
            type = .income
        } else if typeText.contains("支出") || typeText.contains("付款") || typeText.contains("消费") || typeText.contains("转出") {
            type = .expense
        } else {
            // 没有收支列时用正负号判断（支出为负是常见导出格式）
            type = rawAmount < 0 ? .expense : .income
        }

        var note = cell(columns.note)
        let counterparty = cell(columns.counterparty)
        if note.isEmpty || note == "/" || note == "-" {
            note = counterparty
        } else if !counterparty.isEmpty && counterparty != "/" && !note.contains(counterparty) {
            note = "\(counterparty) · \(note)"
        }
        if note == "/" || note == "-" { note = "" }

        var category = cell(columns.category)
        if category.isEmpty || category == "/" {
            category = guessCategory(note: note, type: type)
        }

        return ImportedDraft(
            date: date,
            amount: abs(rawAmount),
            type: type,
            category: category,
            note: note
        )
    }

    private static func parseAmount(_ text: String) -> Double? {
        var cleaned = text
        for token in ["¥", "￥", "$", ",", "，", " ", "元", "CNY", "RMB"] {
            cleaned = cleaned.replacingOccurrences(of: token, with: "")
        }
        cleaned = cleaned.trimmingCharacters(in: .whitespaces)
        if cleaned.hasPrefix("(") && cleaned.hasSuffix(")") {
            cleaned = "-" + cleaned.dropFirst().dropLast()
        }
        return Double(cleaned)
    }

    private static let dateFormats = [
        "yyyy-MM-dd HH:mm:ss",
        "yyyy/MM/dd HH:mm:ss",
        "yyyy-MM-dd HH:mm",
        "yyyy/MM/dd HH:mm",
        "yyyy-MM-dd",
        "yyyy/MM/dd",
        "yyyy年M月d日 HH:mm",
        "yyyy年M月d日",
        "yyyy.MM.dd HH:mm",
        "yyyy.MM.dd",
        "MM-dd HH:mm",
        "M月d日 HH:mm",
        "M月d日"
    ]

    private static func parseDate(_ text: String) -> Date? {
        let cleaned = text.trimmingCharacters(in: .whitespaces)
        guard cleaned.count >= 4, cleaned.contains(where: { $0.isNumber }) else { return nil }
        for format in dateFormats {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_CN")
            formatter.timeZone = TimeZone.current
            formatter.dateFormat = format
            if let date = formatter.date(from: cleaned) {
                // 无年份的格式默认落在 2000 年，修正为今年（若在未来则去年）
                if !format.hasPrefix("yyyy") {
                    let calendar = Calendar.current
                    var comps = calendar.dateComponents([.month, .day, .hour, .minute], from: date)
                    comps.year = calendar.component(.year, from: Date())
                    if let fixed = calendar.date(from: comps) {
                        if fixed > Date().addingTimeInterval(86400) {
                            comps.year = (comps.year ?? 2000) - 1
                            return calendar.date(from: comps) ?? fixed
                        }
                        return fixed
                    }
                }
                return date
            }
        }
        return nil
    }

    private static func guessCategory(note: String, type: TxType) -> String {
        if type == .income { return "其他收入" }
        if type == .refund { return "退款" }
        let rules: [(String, [String])] = [
            ("餐饮", ["餐", "饭", "咖啡", "奶茶", "外卖", "美团", "饿了么", "食堂", "食品", "麦当劳", "肯德基", "星巴克"]),
            ("交通", ["地铁", "公交", "打车", "滴滴", "高铁", "机票", "加油", "停车", "12306", "出行"]),
            ("购物", ["淘宝", "京东", "拼多多", "超市", "便利店", "商场", "天猫"]),
            ("居住", ["房租", "水电", "燃气", "物业", "宽带"]),
            ("娱乐", ["电影", "游戏", "视频", "音乐", "会员", "演出"]),
            ("医疗", ["医院", "药", "诊所", "体检"]),
            ("教育", ["课程", "培训", "书", "学费"]),
            ("通讯", ["话费", "流量", "移动", "联通", "电信"])
        ]
        for (category, keywords) in rules {
            if keywords.contains(where: { note.contains($0) }) {
                return category
            }
        }
        return "其他"
    }
}

// MARK: - 账单导入页

struct BillImportView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("themeColor") private var themeColor: String = "purple"

    @State private var showingImporter = false
    @State private var drafts: [ImportedDraft] = []
    @State private var fileName: String = ""
    @State private var errorMessage: String? = nil
    @State private var successMessage: String? = nil

    private var selectedDrafts: [ImportedDraft] { drafts.filter { $0.selected } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                introCard

                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.subheadline)
                        .foregroundColor(.red)
                        .cardStyle(padding: 16)
                }
                if let successMessage = successMessage {
                    Text(successMessage)
                        .font(.subheadline)
                        .foregroundColor(.green)
                        .cardStyle(padding: 16)
                }

                if !drafts.isEmpty {
                    previewCard
                    importButton
                }
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationTitle("账单导入")
        .navigationBarTitleDisplayMode(.inline)
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.commaSeparatedText, .plainText, .data],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("从账单文件批量导入流水")
                .font(.headline)
            Text("支持支付宝、微信导出的 CSV 账单，也兼容包含「日期/时间」和「金额」列的通用 CSV。导入前会先预览，勾选确认后再写入当前账本「\(store.currentLedger.name)」。")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Button(action: { showingImporter = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "doc.badge.plus")
                    Text(drafts.isEmpty ? "选择 CSV 文件" : "重新选择文件")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .nativeGlass(in: Capsule(), interactive: true,
                             tint: AppTheme.from(themeColor).color)
            }
            .buttonStyle(.plain)
            if !fileName.isEmpty {
                Text("已选文件：\(fileName)")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .cardStyle(padding: 18)
    }

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("待导入 \(drafts.count) 笔 · 已选 \(selectedDrafts.count) 笔")
                    .font(.headline)
                Spacer()
                Button(selectedDrafts.count == drafts.count ? "全不选" : "全选") {
                    let target = selectedDrafts.count != drafts.count
                    for index in drafts.indices {
                        drafts[index].selected = target
                    }
                }
                .font(.subheadline)
                .foregroundColor(AppTheme.from(themeColor).color)
                .buttonStyle(.plain)
            }
            .padding(.bottom, 8)

            ForEach(Array(drafts.enumerated()), id: \.element.id) { index, draft in
                HStack(spacing: 12) {
                    Button(action: { drafts[index].selected.toggle() }) {
                        Image(systemName: draft.selected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundColor(draft.selected ? AppTheme.from(themeColor).color : Color(.systemGray3))
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(draft.note.isEmpty ? draft.category : draft.note)
                            .font(.body)
                            .fontWeight(.semibold)
                            .lineLimit(1)
                        Text("\(draft.type.label) · \(draft.category) · \(Format.date(draft.date))")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text((draft.type == .expense ? "-" : "+") + Format.money(draft.amount))
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundColor(draft.type == .expense ? .primary : .green)
                }
                .padding(.vertical, 10)
                .opacity(draft.selected ? 1 : 0.45)

                if index < drafts.count - 1 {
                    Divider().padding(.leading, 34)
                }
            }
        }
        .cardStyle(padding: 18)
    }

    private var importButton: some View {
        Button(action: confirmImport) {
            Text("导入已选 \(selectedDrafts.count) 笔到「\(store.currentLedger.name)」")
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .nativeGlass(in: RoundedRectangle(cornerRadius: 18, style: .continuous),
                             interactive: true,
                             tint: AppTheme.from(themeColor).color)
        }
        .buttonStyle(.plain)
        .disabled(selectedDrafts.isEmpty)
        .opacity(selectedDrafts.isEmpty ? 0.5 : 1)
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        errorMessage = nil
        successMessage = nil
        switch result {
        case .failure(let error):
            errorMessage = "选择文件失败：\(error.localizedDescription)"
        case .success(let urls):
            guard let url = urls.first else { return }
            fileName = url.lastPathComponent
            let accessed = url.startAccessingSecurityScopedResource()
            defer {
                if accessed { url.stopAccessingSecurityScopedResource() }
            }
            do {
                let data = try Data(contentsOf: url)
                drafts = try CSVBillParser.parse(data: data)
            } catch let error as CSVImportError {
                drafts = []
                errorMessage = error.errorDescription
            } catch {
                drafts = []
                errorMessage = "解析失败：\(error.localizedDescription)。请确认文件是支付宝/微信导出的 CSV 账单。"
            }
        }
    }

    private func confirmImport() {
        let records = selectedDrafts.map { draft in
            TransactionRecord(
                type: draft.type,
                amount: draft.amount,
                date: draft.date,
                category: draft.category,
                note: draft.note,
                ledgerId: store.currentLedgerId
            )
        }
        store.addTransactions(records)
        successMessage = "已导入 \(records.count) 笔流水到「\(store.currentLedger.name)」。"
        drafts = []
        fileName = ""
    }
}
