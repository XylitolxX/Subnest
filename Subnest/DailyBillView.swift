import SwiftUI

// MARK: - 每日账单

struct DailyBillView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    var month: Date

    private var dailyItems: [(day: Date, income: Double, expense: Double)] {
        let records = store.transactionsInMonth(month)
        var dict: [Date: (income: Double, expense: Double)] = [:]
        for record in records {
            let day = DateUtil.startOfDay(record.date)
            var entry = dict[day] ?? (income: 0, expense: 0)
            switch record.type {
            case .income:
                entry.income += record.amount
            case .expense:
                entry.expense += record.amount
            case .refund:
                entry.expense -= record.amount
            case .transfer:
                break
            }
            dict[day] = entry
        }
        return dict
            .map { (day: $0.key, income: $0.value.income, expense: $0.value.expense) }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        NavigationStack {
            Group {
                if dailyItems.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "calendar")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("这个月还没有流水")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .pageBackground()
                } else {
                    List {
                        ForEach(Array(dailyItems.enumerated()), id: \.offset) { _, item in
                            HStack {
                                Text(Format.date(item.day))
                                    .font(.subheadline)
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("支出 \(Format.money(item.expense))")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Text("收入 \(Format.money(item.income))")
                                        .font(.footnote)
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("每日账单 · \(Format.monthTitle(month))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
