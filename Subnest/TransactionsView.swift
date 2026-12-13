import SwiftUI

struct AddTransactionRequest: Identifiable {
    var id = UUID()
    var type: TxType
}

struct TransactionsView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("budgetEnabled") private var budgetEnabled: Bool = true
    @AppStorage("themeColor") private var themeColor: String = "purple"

    @State private var month: Date = DateUtil.startOfMonth(Date())
    @State private var addRequest: AddTransactionRequest? = nil
    @State private var editing: TransactionRecord? = nil
    @State private var showingBudget = false

    private var range: (start: Date, end: Date) { DateUtil.monthRange(month) }
    private var monthRecords: [TransactionRecord] { store.transactionsInMonth(month) }
    private var incomeTotal: Double { store.income(from: range.start, to: range.end) }
    private var expenseTotal: Double { store.flowExpense(from: range.start, to: range.end) }
    private var budget: Double { store.budget(for: store.currentLedgerId) }

    var body: some View {
        List {
            headerRow
                .plainRow()

            summaryRow
                .plainRow()

            if budgetEnabled {
                budgetCard
                    .plainRow()
            }

            balanceRow
                .plainRow()

            HStack {
                Text("最近交易")
                    .font(.title3)
                    .fontWeight(.bold)
                Spacer()
                Text("全部 \(monthRecords.count) 笔")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .plainRow()

            if monthRecords.isEmpty {
                VStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Color(.systemGray5))
                        Image(systemName: "list.bullet.rectangle")
                            .font(.system(size: 30))
                            .foregroundColor(.secondary)
                    }
                    .frame(width: 84, height: 84)
                    Text("这个月还没有流水")
                        .font(.headline)
                    Text("点下面按钮，记下这个月的第一笔。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    ThemeCapsuleButton(title: "记一笔") {
                        addRequest = AddTransactionRequest(type: .expense)
                    }
                }
                .frame(maxWidth: .infinity)
                .cardStyle(padding: 24)
                .plainRow()
            } else {
                ForEach(monthRecords) { record in
                    Button(action: { editing = record }) {
                        transactionRow(record)
                    }
                    .buttonStyle(.plain)
                    .plainRow()
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            store.deleteTransaction(record)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .pageBackground()
        .sheet(item: $addRequest) { request in
            TransactionEditView(record: nil, presetType: request.type)
                .environmentObject(store)
        }
        .sheet(item: $editing) { record in
            TransactionEditView(record: record)
                .environmentObject(store)
        }
        .sheet(isPresented: $showingBudget) {
            BudgetEditView()
                .environmentObject(store)
        }
    }

    // MARK: 顶部

    private var headerRow: some View {
        HStack {
            MonthSwitcher(month: $month, titleFont: .title)
            Spacer()
            CircleButton(systemName: "plus") {
                addRequest = AddTransactionRequest(type: .expense)
            }
        }
        .padding(.top, 8)
    }

    private var summaryRow: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: { addRequest = AddTransactionRequest(type: .income) }) {
                summaryCard(symbol: "arrow.down.left", color: .green, title: "收入", amount: incomeTotal)
            }
            .buttonStyle(.plain)

            Button(action: { addRequest = AddTransactionRequest(type: .expense) }) {
                summaryCard(symbol: "arrow.up.right", color: .orange, title: "支出", amount: expenseTotal)
            }
            .buttonStyle(.plain)

            VStack(spacing: 12) {
                capsuleAction(title: "转账", symbol: "arrow.left.arrow.right", color: .primary) {
                    addRequest = AddTransactionRequest(type: .transfer)
                }
                capsuleAction(title: "退款", symbol: "arrow.uturn.backward", color: .red) {
                    addRequest = AddTransactionRequest(type: .refund)
                }
            }
            .frame(width: 104)
        }
    }

    private func summaryCard(symbol: String, color: Color, title: String, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            ZStack {
                Circle().fill(color.opacity(0.15))
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                Text(Format.money(amount))
                    .font(.headline)
                    .foregroundColor(.primary)
            }
        }
        .cardStyle(padding: 16)
    }

    private func capsuleAction(title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .foregroundColor(color)
                Text(title)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Capsule().fill(Palette.cardBackground))
        }
        .buttonStyle(.plain)
    }

    // MARK: 预算

    private var budgetCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("预算", systemImage: "slider.horizontal.3")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: { showingBudget = true }) {
                    HStack(spacing: 2) {
                        Text(budget > 0 ? "调整预算" : "设置预算")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .font(.subheadline)
                    .foregroundColor(AppTheme.from(themeColor).color)
                }
                .buttonStyle(.plain)
            }

            if budget > 0 {
                let used = max(expenseTotal, 0)
                let remaining = budget - used
                HStack(alignment: .firstTextBaseline) {
                    Text(remaining >= 0 ? "还剩 \(Format.money(remaining))" : "已超支 \(Format.money(-remaining))")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(remaining >= 0 ? .primary : .red)
                    Spacer()
                    Text("剩余 \(Format.money(remaining))")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                ProgressView(value: min(used / budget, 1))
                    .tint(used > budget ? .red : AppTheme.from(themeColor).color)
                HStack {
                    Text("已用 \(Format.money(used))")
                    Spacer()
                    Text("预算 \(Format.money(budget))")
                }
                .font(.footnote)
                .foregroundColor(.secondary)
            } else {
                HStack(alignment: .firstTextBaseline) {
                    Text("未设置")
                        .font(.title3)
                        .fontWeight(.bold)
                    Spacer()
                    Text("剩余 —")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                ProgressView(value: 0)
                HStack {
                    Text("已用 —")
                    Spacer()
                    Text("预算 —")
                }
                .font(.footnote)
                .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }

    // MARK: 本月收支 / 转账

    private var balanceRow: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Label("本月收支", systemImage: "creditcard")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(Format.money(incomeTotal - expenseTotal))
                    .font(.title3)
                    .fontWeight(.bold)
                Text("收入减支出")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            .cardStyle(padding: 16)

            VStack(alignment: .leading, spacing: 8) {
                Label("转账", systemImage: "arrow.left.arrow.right")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                HStack {
                    Text("转入")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(Format.money(store.transferTotal(direction: .transferIn, from: range.start, to: range.end)))
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                HStack {
                    Text("转出")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(Format.money(store.transferTotal(direction: .transferOut, from: range.start, to: range.end)))
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
            }
            .cardStyle(padding: 16)
        }
    }

    // MARK: 流水行

    private func transactionRow(_ record: TransactionRecord) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(typeColor(record.type).opacity(0.15))
                Image(systemName: record.type.symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(typeColor(record.type))
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(record.note.isEmpty ? record.category : record.note)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                Text("\(record.type.label)\(record.type == .transfer ? " · " + record.transferDirection.label : " · " + record.category) · \(Format.shortDate(record.date))")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(signedAmount(record))
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(amountColor(record))
        }
        .cardStyle(padding: 14)
    }

    private func typeColor(_ type: TxType) -> Color {
        switch type {
        case .income: return .green
        case .expense: return .orange
        case .transfer: return .gray
        case .refund: return .red
        }
    }

    private func signedAmount(_ record: TransactionRecord) -> String {
        switch record.type {
        case .income, .refund:
            return "+" + Format.money(record.amount)
        case .expense:
            return "-" + Format.money(record.amount)
        case .transfer:
            return (record.transferDirection == .transferIn ? "+" : "-") + Format.money(record.amount)
        }
    }

    private func amountColor(_ record: TransactionRecord) -> Color {
        switch record.type {
        case .income, .refund: return .green
        case .expense: return .primary
        case .transfer: return .secondary
        }
    }
}

// MARK: - 预算设置

struct BudgetEditView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var amountText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("每月预算")
                        Spacer()
                        Text("¥")
                            .foregroundColor(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 140)
                    }
                } footer: {
                    Text("预算按账本分别保存，当前账本：\(store.currentLedger.name)。留空或填 0 表示不设置预算。")
                }
                if store.budget(for: store.currentLedgerId) > 0 {
                    Section {
                        Button(role: .destructive) {
                            store.setBudget(0, for: store.currentLedgerId)
                            dismiss()
                        } label: {
                            Text("清除预算")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                }
            }
            .navigationTitle("设置预算")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        store.setBudget(parseAmount(amountText), for: store.currentLedgerId)
                        dismiss()
                    }
                }
            }
            .onAppear {
                amountText = amountString(store.budget(for: store.currentLedgerId))
            }
        }
    }
}
