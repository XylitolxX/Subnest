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
}

extension Subscription {
    enum CodingKeys: String, CodingKey {
        case id, name, amount, cycle, nextRenewalDate, purchaseDate
        case note, symbol, colorName, isPinned, ledgerId, reminderDays, category
    }

    /// 兼容 v1 存档：category 是后加字段，缺失时给空字符串而不是解码失败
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
    }
}

/// 服务库点「添加」时预填到订阅编辑表单的内容
struct SubscriptionPrefill {
    var name: String
    var category: String
    var symbol: String
    var colorName: String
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

    /// 在 [from, to) 区间内的订阅支出总额
    func expense(from: Date, to: Date) -> Double {
        Double(occurrences(from: from, to: to).count) * amount
    }
}
