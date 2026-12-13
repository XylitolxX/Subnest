import SwiftUI

struct TransactionEditView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    private let existing: TransactionRecord?

    @State private var type: TxType
    @State private var amountText: String
    @State private var date: Date
    @State private var category: String
    @State private var customCategory: String
    @State private var note: String
    @State private var direction: TransferDirection

    init(record: TransactionRecord?, presetType: TxType = .expense, prefill: TransactionPrefill? = nil) {
        self.existing = record
        _type = State(initialValue: record?.type ?? prefill?.type ?? presetType)
        _amountText = State(initialValue: record.map { amountString($0.amount) }
            ?? prefill?.amount.map { amountString($0) } ?? "")
        _date = State(initialValue: record?.date ?? Date())
        _category = State(initialValue: record?.category ?? "")
        _customCategory = State(initialValue: "")
        _note = State(initialValue: record?.note ?? prefill?.note ?? "")
        _direction = State(initialValue: record?.transferDirection ?? .transferOut)
    }

    private var presetCategories: [String] {
        switch type {
        case .income: return ["工资", "奖金", "理财", "兼职", "其他收入"]
        case .expense: return ["餐饮", "交通", "购物", "居住", "娱乐", "医疗", "教育", "通讯", "其他"]
        case .transfer: return ["转账"]
        case .refund: return ["退款", "退货", "报销"]
        }
    }

    private var finalCategory: String {
        let custom = customCategory.trimmingCharacters(in: .whitespaces)
        if !custom.isEmpty { return custom }
        if !category.isEmpty { return category }
        return presetCategories.first ?? "其他"
    }

    private var canSave: Bool {
        parseAmount(amountText) > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("类型", selection: $type) {
                        ForEach(TxType.allCases) { item in
                            Text(item.label).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Text("金额")
                        Spacer()
                        Text("¥")
                            .foregroundColor(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 140)
                            .font(.title3)
                    }

                    if type == .transfer {
                        Picker("方向", selection: $direction) {
                            ForEach(TransferDirection.allCases) { item in
                                Text(item.label).tag(item)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    DatePicker("日期", selection: $date, displayedComponents: .date)
                }

                Section("分类") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 76), spacing: 10)], spacing: 10) {
                        ForEach(presetCategories, id: \.self) { item in
                            Button(action: {
                                category = item
                                customCategory = ""
                            }) {
                                Text(item)
                                    .font(.subheadline)
                                    .fontWeight(category == item && customCategory.isEmpty ? .semibold : .regular)
                                    .foregroundColor(category == item && customCategory.isEmpty ? .white : .primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        Capsule().fill(category == item && customCategory.isEmpty
                                                       ? Color.primary
                                                       : Color(.systemGray5))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                    TextField("自定义分类（可选）", text: $customCategory)
                }

                Section {
                    TextField("备注（可选）", text: $note)
                }

                if let existing = existing {
                    Section {
                        Button(role: .destructive) {
                            store.deleteTransaction(existing)
                            dismiss()
                        } label: {
                            Text("删除这笔流水")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                }
            }
            .navigationTitle(existing == nil ? "记一笔" : "编辑流水")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { Haptics.success(); save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        var record = existing ?? TransactionRecord(
            type: type,
            amount: 0,
            date: date,
            category: finalCategory,
            ledgerId: store.currentLedgerId
        )
        record.type = type
        record.amount = parseAmount(amountText)
        record.date = date
        record.category = finalCategory
        record.note = note
        record.transferDirection = direction
        store.upsertTransaction(record)
        dismiss()
    }
}
