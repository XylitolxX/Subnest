import SwiftUI
import Charts

enum BillSegment: String, CaseIterable, Identifiable {
    case all = "全部"
    case subscription = "订阅"
    case flow = "流水"
    var id: String { rawValue }
}

enum ChartPeriod: String, CaseIterable, Identifiable {
    case weekly = "每周"
    case monthly = "月度"
    case yearly = "年度"
    var id: String { rawValue }
}

struct ChartPoint: Identifiable {
    var id: String { label }
    var label: String
    var subscription: Double
    var flow: Double
    var total: Double { subscription + flow }
}

struct SeriesPoint: Identifiable {
    var id: String { "\(label)-\(series)" }
    var label: String
    var series: String
    var value: Double
    /// 柱子序号（逐根生长延迟用）
    var index: Int = 0
}

struct BillView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("hideAmounts") private var hideAmounts: Bool = false
    @AppStorage("themeColor") private var themeColor: String = "purple"
    @AppStorage("cornerStyle") private var cornerStyle: String = "round"

    private var theme: AppTheme { AppTheme.from(themeColor) }

    @State private var month: Date = DateUtil.startOfMonth(Date())
    @State private var segment: BillSegment = .all
    @State private var period: ChartPeriod = .monthly
    @State private var distributionSegment: BillSegment = .all
    @State private var showingDaily = false
    /// 柱状图生长进度（0→1，首次出现时动画）
    @State private var chartProgress: Double = 0
    /// 支出分布条生长进度
    @State private var distributionProgress: Double = 0
    @State private var scrollProgress: CGFloat = 0

    private var range: (start: Date, end: Date) { DateUtil.monthRange(month) }
    private var subscriptionTotal: Double { store.subscriptionExpense(from: range.start, to: range.end) }
    private var flowTotal: Double { store.flowExpense(from: range.start, to: range.end) }
    private var incomeTotal: Double { store.income(from: range.start, to: range.end) }

    private var headlineTotal: Double {
        switch segment {
        case .all: return subscriptionTotal + flowTotal
        case .subscription: return subscriptionTotal
        case .flow: return flowTotal
        }
    }

    private var balance: Double {
        incomeTotal - subscriptionTotal - flowTotal
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                    .headerShrink(progress: scrollProgress)
                    .trackScroll(coordinateSpaceName: "billScroll", progress: $scrollProgress)
                    .entrance(0)
                gradientCard
                    .entrance(1)
                highlightRow
                    .entrance(2)
                chartCard
                    .entrance(3)
                distributionCard
                    .entrance(4)
                Text("循环订阅按续费计划计入，买断仅在购买日期计入一次，未来日期标为预计；流水按消费日期计入。两者独立统计，不会自动合并或去重。退款会抵扣当月流水支出。外币订阅在汇总中按近似汇率折算人民币。")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                    .entrance(5)
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .coordinateSpace(name: "billScroll")
        .onChange(of: segment) { _, _ in Haptics.selection() }
        .onChange(of: period) { _, _ in Haptics.selection() }
        .onChange(of: distributionSegment) { _, _ in Haptics.selection() }
        .pageBackground()
        .sheet(isPresented: $showingDaily) {
            DailyBillView(month: month)
                .environmentObject(store)
        }
    }

    // MARK: 头部

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("账单总览")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("订阅和流水，这个月花了多少一目了然")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            CircleButton(systemName: "calendar") {
                showingDaily = true
            }
        }
        .padding(.top, 8)
    }

    // MARK: 主题渐变卡

    private var gradientCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("范围", selection: $segment) {
                ForEach(BillSegment.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)

            HStack {
                MonthSwitcher(month: $month, titleFont: .title3)
                Button(action: {
                    withMotionAnimation(Motion.snappy) { hideAmounts.toggle() }
                }) {
                    Image(systemName: hideAmounts ? "eye.slash" : "eye")
                        .foregroundColor(.secondary)
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(PressableButtonStyle(scale: 0.85))
                Spacer()
                Button("每日账单") { showingDaily = true }
                    .font(.subheadline)
                    .foregroundColor(theme.color)
                    .buttonStyle(PressableButtonStyle(scale: 0.94))
            }

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(Format.money(headlineTotal, hidden: hideAmounts))
                        .font(.system(size: 40, weight: .bold))
                        .numericRoll(hideAmounts ? 0 : headlineTotal)
                    Text("含按续费计划推算的订阅支出")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("本期结余")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Text(Format.money(balance, hidden: hideAmounts))
                        .font(.headline)
                        .numericRoll(hideAmounts ? 0 : balance)
                }
            }

            HStack(spacing: 32) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Circle().fill(theme.color).frame(width: 8, height: 8)
                        Text("订阅")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    Text(Format.money(subscriptionTotal, hidden: hideAmounts))
                        .font(.headline)
                        .numericRoll(hideAmounts ? 0 : subscriptionTotal)
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Circle().fill(Palette.flowOrange).frame(width: 8, height: 8)
                        Text("流水")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    Text(Format.money(flowTotal, hidden: hideAmounts))
                        .font(.headline)
                        .numericRoll(hideAmounts ? 0 : flowTotal)
                }
                Spacer()
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: CornerStyle.from(cornerStyle).radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: theme.gradientColors + [Palette.cardBackground],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }

    // MARK: 最贵卡片

    private var highlightRow: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("最贵的订阅")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    IconBadge(symbol: "rectangle.stack.fill", colorName: "theme", size: 32)
                }
                if let sub = store.mostExpensiveSubscription {
                    Text(Format.money(sub.amount, currency: sub.currency, hidden: hideAmounts))
                        .font(.title3)
                        .fontWeight(.bold)
                        .numericRoll(hideAmounts ? 0 : sub.amount)
                    Text(sub.name)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                } else {
                    Text("—")
                        .font(.title3)
                        .fontWeight(.bold)
                    Text("暂无记录")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .cardStyle(padding: 16)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("最贵的消费")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    IconBadge(symbol: "bag.fill", colorName: "orange", size: 32)
                }
                if let record = store.mostExpensiveTransaction(inMonth: month) {
                    Text(Format.money(record.amount, hidden: hideAmounts))
                        .font(.title3)
                        .fontWeight(.bold)
                        .numericRoll(hideAmounts ? 0 : record.amount)
                    Text(record.note.isEmpty ? record.category : record.note)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                } else {
                    Text("—")
                        .font(.title3)
                        .fontWeight(.bold)
                    Text("暂无记录")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .cardStyle(padding: 16)
        }
    }

    // MARK: 图表

    private var chartPoints: [ChartPoint] {
        switch period {
        case .monthly:
            return (0..<6).reversed().map { offset in
                let m = DateUtil.addMonths(-offset, to: DateUtil.startOfMonth(month))
                let r = DateUtil.monthRange(m)
                return ChartPoint(
                    label: Format.monthShort(m),
                    subscription: store.subscriptionExpense(from: r.start, to: r.end),
                    flow: max(store.flowExpense(from: r.start, to: r.end), 0)
                )
            }
        case .weekly:
            let thisWeekStart = weekStart(of: Date())
            return (0..<8).reversed().map { offset in
                let start = DateUtil.addDays(-7 * offset, to: thisWeekStart)
                let end = DateUtil.addDays(7, to: start)
                return ChartPoint(
                    label: Format.shortDate(start),
                    subscription: store.subscriptionExpense(from: start, to: end),
                    flow: max(store.flowExpense(from: start, to: end), 0)
                )
            }
        case .yearly:
            let thisYear = DateUtil.calendar.component(.year, from: month)
            return (0..<4).reversed().map { offset in
                let year = thisYear - offset
                var comps = DateComponents()
                comps.year = year
                comps.month = 1
                comps.day = 1
                let start = DateUtil.calendar.date(from: comps) ?? month
                let end = DateUtil.addYears(1, to: start)
                return ChartPoint(
                    label: "\(year)年",
                    subscription: store.subscriptionExpense(from: start, to: end),
                    flow: max(store.flowExpense(from: start, to: end), 0)
                )
            }
        }
    }

    private func weekStart(of date: Date) -> Date {
        let calendar = DateUtil.calendar
        let weekday = calendar.component(.weekday, from: date)
        // 周一为一周开始：weekday 1=周日，2=周一
        let daysFromMonday = (weekday + 5) % 7
        return DateUtil.startOfDay(DateUtil.addDays(-daysFromMonday, to: date))
    }

    private var seriesPoints: [SeriesPoint] {
        var points: [SeriesPoint] = []
        for (index, point) in chartPoints.enumerated() {
            points.append(SeriesPoint(label: point.label, series: "订阅", value: point.subscription, index: index))
            points.append(SeriesPoint(label: point.label, series: "流水", value: point.flow, index: index))
        }
        return points
    }

    /// 逐根生长：每根柱子按序号错开进度，整体仍由 chartProgress 驱动
    private func barProgress(index: Int) -> Double {
        min(max(chartProgress * 1.7 - Double(index) * 0.09, 0), 1)
    }

    private var averageTotal: Double {
        let points = chartPoints
        guard !points.isEmpty else { return 0 }
        return points.reduce(0) { $0 + $1.total } / Double(points.count)
    }

    private var averageLabel: String {
        switch period {
        case .weekly: return "周均"
        case .monthly: return "月均"
        case .yearly: return "年均"
        }
    }

    private var chartRangeText: String {
        let points = chartPoints
        guard let first = points.first, let last = points.last else { return "" }
        switch period {
        case .monthly:
            let start = DateUtil.addMonths(-5, to: DateUtil.startOfMonth(month))
            return "\(Format.monthTitle(start)) – \(Format.monthTitle(month))"
        case .weekly:
            return "近 8 周"
        case .yearly:
            return "\(first.label) – \(last.label)"
        }
    }

    private var chartCard: some View {
        let points = chartPoints
        let subAverage = points.isEmpty ? 0 : points.reduce(0) { $0 + $1.subscription } / Double(points.count)
        let flowAverage = points.isEmpty ? 0 : points.reduce(0) { $0 + $1.flow } / Double(points.count)

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(period == .monthly ? "月度支出" : (period == .weekly ? "每周支出" : "年度支出"))
                        .font(.headline)
                    Text(chartRangeText)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Picker("周期", selection: $period) {
                    ForEach(ChartPeriod.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
            }

            HStack(spacing: 32) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("订阅\(averageLabel)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Text(Format.money(subAverage, hidden: hideAmounts))
                        .font(.headline)
                        .foregroundColor(theme.color)
                        .numericRoll(hideAmounts ? 0 : subAverage)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("流水\(averageLabel)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Text(Format.money(flowAverage, hidden: hideAmounts))
                        .font(.headline)
                        .foregroundColor(Palette.flowOrange)
                        .numericRoll(hideAmounts ? 0 : flowAverage)
                }
                Spacer()
            }

            Chart {
                ForEach(seriesPoints) { point in
                    BarMark(
                        x: .value("时间", point.label),
                        y: .value("金额", point.value * barProgress(index: point.index))
                    )
                    .foregroundStyle(by: .value("类型", point.series))
                    .cornerRadius(4)
                }
                if averageTotal > 0 {
                    RuleMark(y: .value("平均", averageTotal * chartProgress))
                        .foregroundStyle(Color.green)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                }
            }
            .chartForegroundStyleScale([
                "订阅": theme.color,
                "流水": Palette.flowOrange
            ])
            .chartLegend(.hidden)
            .chartYScale(domain: 0...max(points.map { $0.total }.max() ?? 1, 1))
            .frame(height: 190)
            .animation(Motion.enabled ? Motion.spring : nil, value: period)
            .animation(Motion.enabled ? Motion.spring : nil, value: month)
            .onAppear {
                guard chartProgress == 0 else { return }
                if Motion.enabled {
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.9).delay(0.2)) {
                        chartProgress = 1
                    }
                } else {
                    chartProgress = 1
                }
            }

            HStack(spacing: 18) {
                legendDot(color: theme.color, text: "订阅")
                legendDot(color: Palette.flowOrange, text: "流水")
                legendDot(color: .green, text: "平均")
                Spacer()
            }

            Text("柱形为当期支出（订阅与流水叠加），绿色虚线为\(averageLabel)总支出。")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .cardStyle()
    }

    private func legendDot(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text)
                .font(.footnote)
                .foregroundColor(.secondary)
        }
    }

    // MARK: 支出分布

    private var distributionItems: [(name: String, amount: Double)] {
        switch distributionSegment {
        case .subscription:
            return store.subscriptionDistribution(inMonth: month)
        case .flow:
            return store.flowDistribution(inMonth: month)
        case .all:
            let combined = store.subscriptionDistribution(inMonth: month) + store.flowDistribution(inMonth: month)
            var dict: [String: Double] = [:]
            for item in combined {
                dict[item.name, default: 0] += item.amount
            }
            return dict
                .map { (name: $0.key, amount: $0.value) }
                .sorted { $0.amount > $1.amount }
        }
    }

    private var distributionCard: some View {
        let items = distributionItems
        let maxValue = items.map { $0.amount }.max() ?? 0

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("支出分布")
                        .font(.headline)
                    Text(Format.monthTitle(month))
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Picker("范围", selection: $distributionSegment) {
                    ForEach(BillSegment.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
            }

            if items.isEmpty {
                VStack(spacing: 12) {
                    ZStack {
                        Circle().fill(Color(.systemGray5))
                        Image(systemName: "list.bullet.rectangle")
                            .font(.system(size: 28))
                            .foregroundColor(.secondary)
                    }
                    .frame(width: 80, height: 80)
                    .breathing()
                    Text("这个月还没花钱")
                        .font(.headline)
                    Text("有了订阅或流水，这里会画出钱花在哪儿。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            } else {
                ForEach(Array(items.enumerated()), id: \.offset) { itemIndex, item in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(item.name)
                                .font(.subheadline)
                            Spacer()
                            Text(Format.money(item.amount, hidden: hideAmounts))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .numericRoll(hideAmounts ? 0 : item.amount)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color(.systemGray5))
                                Capsule()
                                    .fill(theme.color)
                                    .frame(width: maxValue > 0
                                           ? geo.size.width * CGFloat(item.amount / maxValue * min(max(distributionProgress * 1.6 - Double(itemIndex) * 0.08, 0), 1))
                                           : 0)
                            }
                        }
                        .frame(height: 8)
                        .animation(Motion.enabled ? Motion.spring : nil, value: item.amount)
                        .animation(Motion.enabled ? Motion.spring : nil, value: maxValue)
                    }
                    .transition(.opacity)
                }
            }
        }
        .cardStyle()
        .animation(Motion.enabled ? Motion.spring : nil, value: distributionSegment)
        .animation(Motion.enabled ? Motion.spring : nil, value: month)
        .onAppear {
            guard distributionProgress == 0 else { return }
            if Motion.enabled {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.9).delay(0.3)) {
                    distributionProgress = 1
                }
            } else {
                distributionProgress = 1
            }
        }
    }
}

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
