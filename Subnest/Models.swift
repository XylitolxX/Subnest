import Foundation

// MARK: - 订阅周期

enum Cycle: String, Codable, CaseIterable, Identifiable {
    case weekly = "每周"
    case monthly = "每月"
    case quarterly = "每季度"
    case yearly = "每年"
    case buyout = "买断"

    var id: String { rawValue }
    var label: String { rawValue }

    var shortLabel: String {
        switch self {
        case .weekly: return "/周"
        case .monthly: return "/月"
        case .quarterly: return "/季"
        case .yearly: return "/年"
        case .buyout: return "一次性"
        }
    }
}

// MARK: - 流水类型

enum TxType: String, Codable, CaseIterable, Identifiable {
    case income = "收入"
    case expense = "支出"
    case transfer = "转账"
    case refund = "退款"

    var id: String { rawValue }
    var label: String { rawValue }

    var symbol: String {
        switch self {
        case .income: return "arrow.down.left"
        case .expense: return "arrow.up.right"
        case .transfer: return "arrow.left.arrow.right"
        case .refund: return "arrow.uturn.backward"
        }
    }
}

enum TransferDirection: String, Codable, CaseIterable, Identifiable {
    case transferIn = "转入"
    case transferOut = "转出"

    var id: String { rawValue }
    var label: String { rawValue }
}

// MARK: - 币种

/// 订阅币种；汇率是写死的近似值，只用于账单汇总折算人民币，不联网更新
enum Currency: String, Codable, CaseIterable, Identifiable {
    case cny = "CNY"
    case usd = "USD"
    case hkd = "HKD"
    case jpy = "JPY"
    case eur = "EUR"
    case gbp = "GBP"
    case krw = "KRW"
    case twd = "TWD"

    var id: String { rawValue }
    var code: String { rawValue }

    var label: String {
        switch self {
        case .cny: return "人民币"
        case .usd: return "美元"
        case .hkd: return "港币"
        case .jpy: return "日元"
        case .eur: return "欧元"
        case .gbp: return "英镑"
        case .krw: return "韩元"
        case .twd: return "台币"
        }
    }

    var symbol: String {
        switch self {
        case .cny: return "¥"
        case .usd: return "$"
        case .hkd: return "HK$"
        case .jpy: return "¥"
        case .eur: return "€"
        case .gbp: return "£"
        case .krw: return "₩"
        case .twd: return "NT$"
        }
    }

    /// 1 单位该币种约合多少人民币（近似汇率，写死常量）
    var rateToCNY: Double {
        switch self {
        case .cny: return 1
        case .usd: return 7.20
        case .hkd: return 0.92
        case .jpy: return 0.047
        case .eur: return 7.80
        case .gbp: return 9.10
        case .krw: return 0.0052
        case .twd: return 0.22
        }
    }

    var pickerLabel: String { "\(code) \(label) \(symbol)" }

    static func from(_ code: String) -> Currency {
        Currency(rawValue: code.uppercased()) ?? .cny
    }
}

// MARK: - 数据模型

struct Subscription: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var amount: Double
    var cycle: Cycle
    var nextRenewalDate: Date
    var purchaseDate: Date
    var note: String = ""
    var symbol: String = "creditcard.fill"
    var colorName: String = "theme"
    var isPinned: Bool = false
    var ledgerId: UUID
    var reminderDays: Int = 1
    var category: String = ""
    /// 币种代码（CNY/USD/...），v4 新增，旧存档缺失时默认 CNY
    var currency: String = "CNY"
    /// 服务库原 App 图标文件名（svc-xxx，不含扩展名），v7 新增，空表示用符号图标
    var iconImage: String = ""
    /// 置顶卡片手动排序序号（v9 新增，旧存档默认 0，按续费日兜底排序）
    var pinnedOrder: Int = 0

    var currencyInfo: Currency { Currency.from(currency) }
    /// 金额折算人民币（近似汇率），账单汇总用
    var amountInCNY: Double { amount * currencyInfo.rateToCNY }
}

extension Subscription {
    enum CodingKeys: String, CodingKey {
        case id, name, amount, cycle, nextRenewalDate, purchaseDate
        case note, symbol, colorName, isPinned, ledgerId, reminderDays, category, currency, iconImage, pinnedOrder
    }

    /// 兼容旧存档：category（v2）、currency（v4）是后加字段，缺失时给默认值而不是解码失败
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        amount = try container.decode(Double.self, forKey: .amount)
        cycle = try container.decode(Cycle.self, forKey: .cycle)
        nextRenewalDate = try container.decode(Date.self, forKey: .nextRenewalDate)
        purchaseDate = try container.decode(Date.self, forKey: .purchaseDate)
        note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""
        symbol = try container.decodeIfPresent(String.self, forKey: .symbol) ?? "creditcard.fill"
        colorName = try container.decodeIfPresent(String.self, forKey: .colorName) ?? "theme"
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        ledgerId = try container.decode(UUID.self, forKey: .ledgerId)
        reminderDays = try container.decodeIfPresent(Int.self, forKey: .reminderDays) ?? 1
        category = try container.decodeIfPresent(String.self, forKey: .category) ?? ""
        currency = try container.decodeIfPresent(String.self, forKey: .currency) ?? "CNY"
        iconImage = try container.decodeIfPresent(String.self, forKey: .iconImage) ?? ""
        pinnedOrder = try container.decodeIfPresent(Int.self, forKey: .pinnedOrder) ?? 0
    }
}

/// 服务库点「添加」时预填到订阅编辑表单的内容
struct SubscriptionPrefill {
    var name: String
    var category: String
    var symbol: String
    var colorName: String
    var iconImage: String = ""
    /// 置顶卡片手动排序序号（v9 新增，旧存档默认 0，按续费日兜底排序）
    var pinnedOrder: Int = 0
}

struct TransactionRecord: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var type: TxType
    var amount: Double
    var date: Date
    var category: String
    var note: String = ""
    var ledgerId: UUID
    var transferDirection: TransferDirection = .transferOut
}

struct Ledger: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
}

// MARK: - 日期工具

enum DateUtil {
    static var calendar: Calendar { Calendar.current }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func startOfMonth(_ date: Date) -> Date {
        let comps = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: comps) ?? date
    }

    /// 返回 [月初, 下月初)
    static func monthRange(_ date: Date) -> (start: Date, end: Date) {
        let start = startOfMonth(date)
        let end = calendar.date(byAdding: .month, value: 1, to: start) ?? start
        return (start, end)
    }

    static func addMonths(_ value: Int, to date: Date) -> Date {
        calendar.date(byAdding: .month, value: value, to: date) ?? date
    }

    static func addDays(_ value: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: value, to: date) ?? date
    }

    static func addYears(_ value: Int, to date: Date) -> Date {
        calendar.date(byAdding: .year, value: value, to: date) ?? date
    }

    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        let a = startOfDay(from)
        let b = startOfDay(to)
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }

    /// 按周期推算日期，multiplier 可为负（向前推）
    static func advance(_ date: Date, cycle: Cycle, steps: Int) -> Date {
        switch cycle {
        case .weekly:
            return calendar.date(byAdding: .day, value: 7 * steps, to: date) ?? date
        case .monthly:
            return calendar.date(byAdding: .month, value: steps, to: date) ?? date
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3 * steps, to: date) ?? date
        case .yearly:
            return calendar.date(byAdding: .year, value: steps, to: date) ?? date
        case .buyout:
            return date
        }
    }
}

// MARK: - 订阅日期推算

extension Subscription {
    /// 下一次续费日（买断返回购买日）。若记录的续费日已过去，按周期往后推到今天或之后。
    func upcomingRenewal(from reference: Date = Date()) -> Date {
        if cycle == .buyout { return purchaseDate }
        let today = DateUtil.startOfDay(reference)
        var date = nextRenewalDate
        var guardCount = 0
        while DateUtil.startOfDay(date) < today && guardCount < 2000 {
            date = DateUtil.advance(date, cycle: cycle, steps: 1)
            guardCount += 1
        }
        return date
    }

    /// 在 [from, to) 区间内所有续费日期（买断只算购买日一次）
    func occurrences(from: Date, to: Date) -> [Date] {
        if cycle == .buyout {
            if purchaseDate >= from && purchaseDate < to {
                return [purchaseDate]
            }
            return []
        }
        var date = nextRenewalDate
        var guardCount = 0
        // 先往前推到区间开始之前
        while date >= from && guardCount < 2000 {
            date = DateUtil.advance(date, cycle: cycle, steps: -1)
            guardCount += 1
        }
        var result: [Date] = []
        guardCount = 0
        while date < to && guardCount < 2000 {
            date = DateUtil.advance(date, cycle: cycle, steps: 1)
            if date >= from && date < to {
                result.append(date)
            }
            guardCount += 1
        }
        return result
    }

    /// 在 [from, to) 区间内的订阅支出总额（原币种）
    func expense(from: Date, to: Date) -> Double {
        Double(occurrences(from: from, to: to).count) * amount
    }

    /// 在 [from, to) 区间内的订阅支出总额（折算人民币，账单汇总用）
    func expenseInCNY(from: Date, to: Date) -> Double {
        expense(from: from, to: to) * currencyInfo.rateToCNY
    }
}

/// 截图识别 / URL Scheme 预填流水表单的内容
struct TransactionPrefill: Identifiable {
    var id = UUID()
    var type: TxType = .expense
    var amount: Double? = nil
    var note: String = ""
}
