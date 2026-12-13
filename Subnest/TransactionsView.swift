import SwiftUI
import PhotosUI
import UIKit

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
    @State private var screenshotItem: PhotosPickerItem? = nil
    @State private var ocrPrefill: TransactionPrefill? = nil
    @State private var isRecognizing = false
    @State private var ocrFailed = false
    @State private var scrollProgress: CGFloat = 0
    @State private var showingDetail = false
    @State private var showingScreenshotPicker = false
    @State private var shinePhase: CGFloat = -1

    private var range: (start: Date, end: Date) { DateUtil.monthRange(month) }
    private var monthRecords: [TransactionRecord] { store.transactionsInMonth(month) }
    private var incomeTotal: Double { store.income(from: range.start, to: range.end) }
    private var expenseTotal: Double { store.flowExpense(from: range.start, to: range.end) }
    private var budget: Double { store.budget(for: store.currentLedgerId) }

    var body: some View {
        List {
            headerRow
                .headerShrink(progress: scrollProgress)
                .trackScroll(coordinateSpaceName: "txScroll", progress: $scrollProgress)
                .entrance(0)
                .plainRow()

            summaryRow
                .entrance(1)
                .plainRow()

            Button(action: { showingDetail = true }) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(AppTheme.from(themeColor).color.opacity(0.15))
                        Image(systemName: "chart.pie")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppTheme.from(themeColor).color)
                    }
                    .frame(width: 32, height: 32)
                    Text("本月详情")
                        .foregroundColor(.primary)
                    Spacer()
                    Text(budgetEnabled && budget > 0 ? "预算已用 \(Int(min(expenseTotal / budget, 9.99) * 100))%" : "预算 · 结余 · 转账")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(.systemGray3))
                }
                .cardStyle(padding: 14)
            }
            .buttonStyle(PressableButtonStyle(scale: 0.98))
            .entrance(2)
            .plainRow()

            HStack {
                Text("最近交易")
                    .font(.title3)
                    .fontWeight(.bold)
                Spacer()
                Text("全部 \(monthRecords.count) 笔")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .contentTransition(.numericText(value: Double(monthRecords.count)))
                    .animation(Motion.enabled ? Motion.snappy : nil, value: monthRecords.count)
            }
            .entrance(4)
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
                    .breathing()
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
                .entrance(5)
                .transition(.softFade)
                .plainRow()
            } else {
                ForEach(Array(monthRecords.enumerated()), id: \.element.id) { index, record in
                    Button(action: { editing = record }) {
                        transactionRow(record)
                    }
                    .buttonStyle(PressableButtonStyle(scale: 0.98))
                    .entrance(5 + index)
                    .transition(.softFade)
                    .plainRow()
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            store.deleteTransaction(record)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                        Button {
                            editing = record
                        } label: {
                            Label("编辑", systemImage: "pencil")
                        }
                        .tint(AppTheme.from(themeColor).color)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .coordinateSpace(name: "txScroll")
        .animation(Motion.enabled ? Motion.spring : nil, value: month)
        .pageBackground()
        .sheet(item: $addRequest) { request in
            TransactionEditView(record: nil, presetType: request.type)
                .environmentObject(store)
        }
        .sheet(item: $editing) { record in
            TransactionEditView(record: record)
                .environmentObject(store)
        }
        .sheet(isPresented: $showingDetail) {
            monthDetailSheet
        }
        .photosPicker(isPresented: $showingScreenshotPicker, selection: $screenshotItem, matching: .images)
        .sheet(isPresented: $showingBudget) {
            BudgetEditView()
                .environmentObject(store)
        }
        .sheet(item: $ocrPrefill) { prefill in
            TransactionEditView(record: nil, presetType: prefill.type, prefill: prefill)
                .environmentObject(store)
        }
        .overlay {
            if isRecognizing {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("正在识别截图…")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(24)
                .nativeGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
        }
        .alert("没识别出来", isPresented: $ocrFailed) {
            Button("手动记一笔") {
                addRequest = AddTransactionRequest(type: .expense)
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("这张截图里没找到金额和商户，换一张支付成功页的截图试试，或手动记一笔。")
        }
        .onChange(of: screenshotItem) { _, newItem in
            guard let newItem = newItem else { return }
            screenshotItem = nil
            recognizeScreenshot(newItem)
        }
    }

    /// 本月详情二级页：预算、结余、转账/退款/截图等次要操作集中在这里
    private var monthDetailSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if budgetEnabled {
                        budgetCard
                            .entrance(0)
                    }
                    balanceRow
                        .entrance(1)
                    HStack(spacing: 12) {
                        capsuleAction(title: "转账", symbol: "arrow.left.arrow.right", color: .primary) {
                            showingDetail = false
                            addRequest = AddTransactionRequest(type: .transfer)
                        }
                        capsuleAction(title: "退款", symbol: "arrow.uturn.backward", color: .red) {
                            showingDetail = false
                            addRequest = AddTransactionRequest(type: .refund)
                        }
                    }
                    .entrance(2)
                    HStack(spacing: 12) {
                        capsuleAction(title: "截图记账", symbol: "camera.viewfinder",
                                      color: AppTheme.from(themeColor).color) {
                            showingDetail = false
                            showingScreenshotPicker = true
                        }
                        capsuleAction(title: "预算设置", symbol: "gauge.with.dots.needle.33percent",
                                      color: .orange) {
                            showingDetail = false
                            showingBudget = true
                        }
                    }
                    .entrance(3)
                }
                .padding(Design.pagePadding)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationTitle("本月详情")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: 顶部

    private var headerRow: some View {
        HStack(spacing: 12) {
            MonthSwitcher(month: $month, titleFont: .title)
            Spacer()
            Menu {
                Button {
                    showingScreenshotPicker = true
                } label: {
                    Label("截图记账", systemImage: "camera.viewfinder")
                }
                Button {
                    addRequest = AddTransactionRequest(type: .transfer)
                } label: {
                    Label("转账", systemImage: "arrow.left.arrow.right")
                }
                Button {
                    addRequest = AddTransactionRequest(type: .refund)
                } label: {
                    Label("退款", systemImage: "arrow.uturn.backward")
                }
                Divider()
                Button {
                    showingBudget = true
                } label: {
                    Label("预算设置", systemImage: "gauge.with.dots.needle.33percent")
                }
                Button {
                    showingDetail = true
                } label: {
                    Label("本月详情", systemImage: "chart.pie")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 48, height: 48)
                    .nativeGlass(in: Circle(), interactive: true)
            }
            .accessibilityLabel("更多")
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
            .buttonStyle(PressableButtonStyle(scale: 0.97))

            Button(action: { addRequest = AddTransactionRequest(type: .expense) }) {
                summaryCard(symbol: "arrow.up.right", color: .orange, title: "支出", amount: expenseTotal)
            }
            .buttonStyle(PressableButtonStyle(scale: 0.97))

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
                    .numericRoll(amount)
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
        .buttonStyle(PressableButtonStyle())
    }

    /// 截图记账：选图 → Vision OCR → 预填表单
    private func recognizeScreenshot(_ item: PhotosPickerItem) {
        isRecognizing = true
        Task {
            var prefill: TransactionPrefill? = nil
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                prefill = await ScreenshotRecognizer.recognize(image: image)
            }
            await MainActor.run {
                isRecognizing = false
                if let prefill = prefill {
                    ocrPrefill = prefill
                } else {
                    ocrFailed = true
                }
            }
        }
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
                .buttonStyle(PressableButtonStyle(scale: 0.94))
            }

            if budget > 0 {
                let used = max(expenseTotal, 0)
                let remaining = budget - used
                HStack(alignment: .firstTextBaseline) {
                    Text(remaining >= 0 ? "还剩 \(Format.money(remaining))" : "已超支 \(Format.money(-remaining))")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(remaining >= 0 ? .primary : .red)
                        .numericRoll(remaining)
                    Spacer()
                    Text("剩余 \(Format.money(remaining))")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .numericRoll(remaining)
                }
                budgetProgressBar(used: used, budget: budget)
                HStack {
                    Text("已用 \(Format.money(used))")
                        .numericRoll(used)
                    Spacer()
                    Text("预算 \(Format.money(budget))")
                        .numericRoll(budget)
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
                budgetProgressBar(used: 0, budget: 1)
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

    /// 预算进度条：宽度 spring 动画，超支时平滑变红
    private func budgetProgressBar(used: Double, budget: Double) -> some View {
        let fraction = budget > 0 ? min(max(used / budget, 0), 1) : 0
        let overBudget = used > budget
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color(.systemGray5))
                Capsule()
                    .fill(overBudget ? Color.red : AppTheme.from(themeColor).color)
                    .frame(width: geo.size.width * CGFloat(fraction))
                    .overlay(
                        // 低频流动光泽：一道柔光缓慢扫过进度条
                        LinearGradient(
                            colors: [Color.white.opacity(0), Color.white.opacity(0.35), Color.white.opacity(0)],
                            startPoint: .leading, endPoint: .trailing
                        )
                        .frame(width: geo.size.width * 0.35)
                        .offset(x: shinePhase * geo.size.width)
                        .opacity(Motion.enabled && fraction > 0.05 ? 1 : 0)
                    )
                    .clipShape(Capsule())
            }
        }
        .frame(height: 8)
        .onAppear {
            guard Motion.enabled, shinePhase == -1 else { return }
            withAnimation(.linear(duration: 2.8).repeatForever(autoreverses: false)) {
                shinePhase = 1.4
            }
        }
        .animation(Motion.enabled ? Motion.spring : nil, value: fraction)
        .animation(Motion.enabled ? .easeInOut(duration: 0.3) : nil, value: overBudget)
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
                    .numericRoll(incomeTotal - expenseTotal)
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
                        .numericRoll(store.transferTotal(direction: .transferIn, from: range.start, to: range.end))
                }
                .font(.subheadline)
                HStack {
                    Text("转出")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(Format.money(store.transferTotal(direction: .transferOut, from: range.start, to: range.end)))
                        .fontWeight(.semibold)
                        .numericRoll(store.transferTotal(direction: .transferOut, from: range.start, to: range.end))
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
