import SwiftUI

struct SubscriptionEditView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @AppStorage("themeColor") private var themeColor: String = "purple"

    private func resolvedColor(_ name: String) -> Color {
        name == "theme" ? AppTheme.from(themeColor).color : Palette.color(name)
    }

    private let existing: Subscription?
    private let onSave: (() -> Void)?

    @State private var name: String
    @State private var amountText: String
    @State private var cycle: Cycle
    @State private var renewalDate: Date
    @State private var purchaseDate: Date
    @State private var note: String
    @State private var symbol: String
    @State private var colorName: String
    @State private var isPinned: Bool
    @State private var reminderDays: Int
    @State private var category: String
    @State private var currency: String
    @State private var iconImage: String

    private let symbols = [
        "creditcard.fill", "play.tv.fill", "music.note", "film.fill",
        "gamecontroller.fill", "cloud.fill", "wifi", "phone.fill",
        "bolt.fill", "cart.fill", "book.fill", "dumbbell.fill",
        "car.fill", "house.fill", "heart.fill", "star.fill",
        "gift.fill", "ticket.fill", "newspaper.fill", "graduationcap.fill",
        "briefcase.fill", "banknote.fill", "globe", "lock.fill",
        "play.rectangle.fill", "headphones", "externaldrive.fill", "sparkles",
        "bag.fill", "fork.knife", "message.fill", "bubble.left.fill",
        "wrench.and.screwdriver.fill", "figure.run", "leaf.fill", "crown.fill"
    ]

    init(subscription: Subscription?, prefill: SubscriptionPrefill? = nil, onSave: (() -> Void)? = nil) {
        self.existing = subscription
        self.onSave = onSave
        _name = State(initialValue: subscription?.name ?? prefill?.name ?? "")
        _amountText = State(initialValue: subscription.map { amountString($0.amount) } ?? "")
        _cycle = State(initialValue: subscription?.cycle ?? .monthly)
        _renewalDate = State(initialValue: subscription?.nextRenewalDate ?? DateUtil.addMonths(1, to: Date()))
        _purchaseDate = State(initialValue: subscription?.purchaseDate ?? Date())
        _note = State(initialValue: subscription?.note ?? "")
        _symbol = State(initialValue: subscription?.symbol ?? prefill?.symbol ?? "creditcard.fill")
        _colorName = State(initialValue: subscription?.colorName ?? prefill?.colorName ?? "theme")
        _isPinned = State(initialValue: subscription?.isPinned ?? false)
        _reminderDays = State(initialValue: subscription?.reminderDays ?? 1)
        _category = State(initialValue: subscription?.category ?? prefill?.category ?? "")
        _currency = State(initialValue: subscription?.currency ?? "CNY")
        _iconImage = State(initialValue: subscription?.iconImage ?? prefill?.iconImage ?? "")
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && parseAmount(amountText) > 0
    }

    private var pinnedFull: Bool {
        let others = store.currentSubscriptions.filter { $0.isPinned && $0.id != existing?.id }.count
        return others >= Store.maxPinned
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("订阅名称，如 iCloud+", text: $name)
                    Picker("币种", selection: $currency) {
                        ForEach(Currency.allCases) { item in
                            Text(item.pickerLabel).tag(item.code)
                        }
                    }
                    HStack {
                        Text("金额")
                        Spacer()
                        Text(Currency.from(currency).symbol)
                            .foregroundColor(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 120)
                    }
                    Picker("周期", selection: $cycle) {
                        ForEach(Cycle.allCases) { item in
                            Text(item.label).tag(item)
                        }
                    }
                    if cycle == .buyout {
                        DatePicker("购买日期", selection: $purchaseDate, displayedComponents: .date)
                    } else {
                        DatePicker("下次续费日期", selection: $renewalDate, displayedComponents: .date)
                    }
                }

                Section("图标") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 12)], spacing: 12) {
                        ForEach(symbols, id: \.self) { item in
                            Button(action: { symbol = item; iconImage = "" }) {
                                Image(systemName: item)
                                    .font(.system(size: 20))
                                    .foregroundColor(symbol == item ? .white : resolvedColor(colorName))
                                    .frame(width: 48, height: 48)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(symbol == item ? resolvedColor(colorName) : resolvedColor(colorName).opacity(0.15))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("颜色") {
                    HStack(spacing: 14) {
                        ForEach(Palette.colorNames, id: \.self) { item in
                            Button(action: { colorName = item }) {
                                ZStack {
                                    Circle()
                                        .fill(resolvedColor(item))
                                        .frame(width: 30, height: 30)
                                    if colorName == item {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section {
                    if cycle != .buyout {
                        Picker("续费提醒", selection: $reminderDays) {
                            Text("当天提醒").tag(0)
                            Text("提前 1 天").tag(1)
                            Text("提前 2 天").tag(2)
                            Text("提前 3 天").tag(3)
                            Text("提前 7 天").tag(7)
                        }
                    }
                    TextField("分类（可选），如 影音视频", text: $category)
                    Toggle("置顶到订阅页顶部", isOn: $isPinned)
                        .disabled(pinnedFull && !isPinned)
                    TextField("备注（可选）", text: $note)
                } footer: {
                    if pinnedFull && !isPinned {
                        Text("置顶已满 \(Store.maxPinned) 份，先取消一份再设置。")
                    } else if cycle != .buyout {
                        Text("提醒会在续费日当天或提前天数的上午 9 点通过本地通知发出。")
                    }
                }

                if let existing = existing {
                    Section {
                        Button(role: .destructive) {
                            store.deleteSubscription(existing)
                            dismiss()
                        } label: {
                            Text("删除这份订阅")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                }
            }
            .navigationTitle(existing == nil ? "添加订阅" : "编辑订阅")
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
        var sub = existing ?? Subscription(
            name: "",
            amount: 0,
            cycle: .monthly,
            nextRenewalDate: renewalDate,
            purchaseDate: purchaseDate,
            ledgerId: store.currentLedgerId
        )
        sub.name = name.trimmingCharacters(in: .whitespaces)
        sub.amount = parseAmount(amountText)
        sub.cycle = cycle
        sub.nextRenewalDate = renewalDate
        sub.purchaseDate = purchaseDate
        sub.note = note
        sub.symbol = symbol
        sub.colorName = colorName
        sub.isPinned = isPinned && !pinnedFull ? true : (existing?.isPinned == true && isPinned)
        sub.reminderDays = reminderDays
        sub.category = category.trimmingCharacters(in: .whitespaces)
        sub.currency = currency
        sub.iconImage = iconImage
        store.upsertSubscription(sub)
        onSave?()
        dismiss()
    }
}
