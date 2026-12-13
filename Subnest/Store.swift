import Foundation
import SwiftUI
import UserNotifications

// MARK: - 本地通知

enum NotificationManager {
    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    static func schedule(for subscription: Subscription) {
        cancel(for: subscription)
        guard subscription.cycle != .buyout else { return }
        let renewal = subscription.upcomingRenewal()
        guard let remindDay = Calendar.current.date(byAdding: .day, value: -subscription.reminderDays, to: renewal) else { return }
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: remindDay)
        comps.hour = 9
        comps.minute = 0
        guard let fireDate = Calendar.current.date(from: comps), fireDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "订阅续费提醒"
        content.body = "\(subscription.name) 将于 \(Format.date(renewal)) 续费 \(Format.money(subscription.amount, currency: subscription.currency))，记得确认是否继续。"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: subscription.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    static func cancel(for subscription: Subscription) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [subscription.id.uuidString])
    }
}

// MARK: - 数据存储

final class Store: ObservableObject {
    /// 首页主要订阅卡片上限
    static let maxPinned = 6

    @Published var subscriptions: [Subscription] = [] { didSet { save() } }
    @Published var transactions: [TransactionRecord] = [] { didSet { save() } }
    @Published var ledgers: [Ledger] = [] { didSet { save() } }
    /// key 为账本 id 的 uuidString，value 为每月预算
    @Published var budgets: [String: Double] = [:] { didSet { save() } }
    @Published var currentLedgerId: UUID = UUID() { didSet { save() } }

    private var isLoading = true

    struct AppData: Codable {
        var subscriptions: [Subscription]
        var transactions: [TransactionRecord]
        var ledgers: [Ledger]
        var budgets: [String: Double]
        var currentLedgerId: UUID
    }

    private var fileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return docs.appendingPathComponent("subnest.json")
    }

    init() {
        load()
        isLoading = false
    }

    private func load() {
        if let data = try? Data(contentsOf: fileURL) {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            if let decoded = try? decoder.decode(AppData.self, from: data), !decoded.ledgers.isEmpty {
                subscriptions = decoded.subscriptions
                transactions = decoded.transactions
                ledgers = decoded.ledgers
                budgets = decoded.budgets
                if decoded.ledgers.contains(where: { $0.id == decoded.currentLedgerId }) {
                    currentLedgerId = decoded.currentLedgerId
                } else {
                    currentLedgerId = decoded.ledgers[0].id
                }
                return
            }
        }
        let defaultLedger = Ledger(name: "默认账本")
        ledgers = [defaultLedger]
        currentLedgerId = defaultLedger.id
    }

    private func save() {
        guard !isLoading else { return }
        let data = AppData(
            subscriptions: subscriptions,
            transactions: transactions,
            ledgers: ledgers,
            budgets: budgets,
            currentLedgerId: currentLedgerId
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let encoded = try? encoder.encode(data) {
            try? encoded.write(to: fileURL, options: [.atomic])
        }
    }

    // MARK: 当前账本数据

    var currentLedger: Ledger {
        ledgers.first(where: { $0.id == currentLedgerId }) ?? ledgers.first ?? Ledger(name: "默认账本")
    }

    var currentSubscriptions: [Subscription] {
        subscriptions.filter { $0.ledgerId == currentLedgerId }
    }

    var currentTransactions: [TransactionRecord] {
        transactions.filter { $0.ledgerId == currentLedgerId }
    }

    var pinnedSubscriptions: [Subscription] {
        currentSubscriptions
            .filter { $0.isPinned }
            .sorted {
                if $0.pinnedOrder != $1.pinnedOrder {
                    return $0.pinnedOrder < $1.pinnedOrder
                }
                return $0.upcomingRenewal() < $1.upcomingRenewal()
            }
    }

    /// 置顶卡片长按拖动排序：按新顺序写入 pinnedOrder
    func reorderPinned(ids: [UUID]) {
        withMotionAnimation(Motion.liquid) {
            for (index, id) in ids.enumerated() {
                if let i = subscriptions.firstIndex(where: { $0.id == id }) {
                    subscriptions[i].pinnedOrder = index
                }
            }
        }
        save()
    }

    // MARK: 订阅增删改

    func upsertSubscription(_ subscription: Subscription) {
        withMotionAnimation {
            if let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) {
                subscriptions[index] = subscription
            } else {
                subscriptions.append(subscription)
            }
        }
        NotificationManager.requestAuthorization()
        NotificationManager.schedule(for: subscription)
    }

    func deleteSubscription(_ subscription: Subscription) {
        Haptics.medium()
        NotificationManager.cancel(for: subscription)
        withMotionAnimation {
            subscriptions.removeAll { $0.id == subscription.id }
        }
    }

    func setPinned(_ subscription: Subscription, pinned: Bool) {
        guard let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) else { return }
        if pinned && !subscriptions[index].isPinned {
            let pinnedCount = currentSubscriptions.filter { $0.isPinned }.count
            guard pinnedCount < Store.maxPinned else { return }
        }
        withMotionAnimation(Motion.snappy) {
            subscriptions[index].isPinned = pinned
            if pinned {
                subscriptions[index].pinnedOrder =
                    (currentSubscriptions.filter { $0.isPinned }.map { $0.pinnedOrder }.max() ?? -1) + 1
            }
        }
    }

    // MARK: 流水增删改

    func upsertTransaction(_ record: TransactionRecord) {
        withMotionAnimation {
            if let index = transactions.firstIndex(where: { $0.id == record.id }) {
                transactions[index] = record
            } else {
                transactions.append(record)
            }
        }
    }

    func deleteTransaction(_ record: TransactionRecord) {
        Haptics.medium()
        withMotionAnimation {
            transactions.removeAll { $0.id == record.id }
        }
    }

    // MARK: 账本

    func addLedger(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        ledgers.append(Ledger(name: trimmed))
    }

    func renameLedger(_ ledger: Ledger, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = ledgers.firstIndex(where: { $0.id == ledger.id }) else { return }
        ledgers[index].name = trimmed
    }

    func deleteLedger(_ ledger: Ledger) {
        guard ledgers.count > 1 else { return }
        for sub in subscriptions where sub.ledgerId == ledger.id {
            NotificationManager.cancel(for: sub)
        }
        subscriptions.removeAll { $0.ledgerId == ledger.id }
        transactions.removeAll { $0.ledgerId == ledger.id }
        budgets.removeValue(forKey: ledger.id.uuidString)
        ledgers.removeAll { $0.id == ledger.id }
        if currentLedgerId == ledger.id, let first = ledgers.first {
            currentLedgerId = first.id
        }
    }

    func switchLedger(_ ledger: Ledger) {
        currentLedgerId = ledger.id
    }

    // MARK: 预算

    func budget(for ledgerId: UUID) -> Double {
        budgets[ledgerId.uuidString] ?? 0
    }

    func setBudget(_ amount: Double, for ledgerId: UUID) {
        if amount > 0 {
            budgets[ledgerId.uuidString] = amount
        } else {
            budgets.removeValue(forKey: ledgerId.uuidString)
        }
    }

    /// 批量写入流水（账单导入用，一次赋值只触发一次保存）
    func addTransactions(_ records: [TransactionRecord]) {
        guard !records.isEmpty else { return }
        withMotionAnimation {
            transactions.append(contentsOf: records)
        }
    }

    // MARK: 数据备份（导出 / 导入 JSON，替代 iCloud 同步）

    func exportAppData() -> AppData {
        AppData(
            subscriptions: subscriptions,
            transactions: transactions,
            ledgers: ledgers,
            budgets: budgets,
            currentLedgerId: currentLedgerId
        )
    }

    /// 用备份数据整体覆盖当前数据；账本为空视为无效备份，抛错不覆盖
    func importAppData(_ data: AppData) throws {
        guard !data.ledgers.isEmpty else {
            throw NSError(domain: "SubnestBackup", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "备份文件里没有账本数据，已取消导入。"])
        }
        for sub in subscriptions {
            NotificationManager.cancel(for: sub)
        }
        subscriptions = data.subscriptions
        transactions = data.transactions
        ledgers = data.ledgers
        budgets = data.budgets
        currentLedgerId = data.ledgers.contains(where: { $0.id == data.currentLedgerId })
            ? data.currentLedgerId
            : data.ledgers[0].id
        for sub in subscriptions {
            NotificationManager.schedule(for: sub)
        }
    }

    // MARK: 统计（当前账本）

    /// 订阅支出：区间内续费计划金额之和（外币按近似汇率折算人民币）
    func subscriptionExpense(from: Date, to: Date) -> Double {
        currentSubscriptions.reduce(0) { $0 + $1.expenseInCNY(from: from, to: to) }
    }

    /// 流水支出：支出减退款（退款抵扣支出）
    func flowExpense(from: Date, to: Date) -> Double {
        var total = 0.0
        for record in currentTransactions where record.date >= from && record.date < to {
            if record.type == .expense { total += record.amount }
            if record.type == .refund { total -= record.amount }
        }
        return total
    }

    func income(from: Date, to: Date) -> Double {
        currentTransactions
            .filter { $0.type == .income && $0.date >= from && $0.date < to }
            .reduce(0) { $0 + $1.amount }
    }

    func expenseOnly(from: Date, to: Date) -> Double {
        currentTransactions
            .filter { $0.type == .expense && $0.date >= from && $0.date < to }
            .reduce(0) { $0 + $1.amount }
    }

    func refundTotal(from: Date, to: Date) -> Double {
        currentTransactions
            .filter { $0.type == .refund && $0.date >= from && $0.date < to }
            .reduce(0) { $0 + $1.amount }
    }

    func transferTotal(direction: TransferDirection, from: Date, to: Date) -> Double {
        currentTransactions
            .filter { $0.type == .transfer && $0.transferDirection == direction && $0.date >= from && $0.date < to }
            .reduce(0) { $0 + $1.amount }
    }

    func transactionsInMonth(_ month: Date) -> [TransactionRecord] {
        let range = DateUtil.monthRange(month)
        return currentTransactions
            .filter { $0.date >= range.start && $0.date < range.end }
            .sorted { $0.date > $1.date }
    }

    var mostExpensiveSubscription: Subscription? {
        currentSubscriptions.max(by: { $0.amountInCNY < $1.amountInCNY })
    }

    func mostExpensiveTransaction(inMonth month: Date) -> TransactionRecord? {
        transactionsInMonth(month)
            .filter { $0.type == .expense }
            .max(by: { $0.amount < $1.amount })
    }

    /// 当月订阅支出按名称汇总
    func subscriptionDistribution(inMonth month: Date) -> [(name: String, amount: Double)] {
        let range = DateUtil.monthRange(month)
        var items: [(name: String, amount: Double)] = []
        for sub in currentSubscriptions {
            let value = sub.expenseInCNY(from: range.start, to: range.end)
            if value > 0 {
                items.append((name: sub.name, amount: value))
            }
        }
        return items.sorted { $0.amount > $1.amount }
    }

    /// 当月流水支出按分类汇总（仅支出类）
    func flowDistribution(inMonth month: Date) -> [(name: String, amount: Double)] {
        var dict: [String: Double] = [:]
        for record in transactionsInMonth(month) where record.type == .expense {
            dict[record.category, default: 0] += record.amount
        }
        return dict
            .map { (name: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }
}
