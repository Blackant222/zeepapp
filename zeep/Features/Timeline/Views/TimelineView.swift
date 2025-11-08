//
//  TimelineView.swift
//  zeep
//
//  Timeline View
//  Visualizes health data over time with charts
//

import SwiftUI
import Charts

// MARK: - Timeline View

struct TimelineView: View {
    // MARK: - Properties
    
    @StateObject private var viewModel = TimelineViewModel()
    @State private var selectedPeriod: TimePeriod = .week
    @State private var selectedMetric: HealthMetricType = .heartRate
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ZeepSpacing.xl) {
                    // Period Selector
                    periodSelector
                    
                    // Main Chart
                    mainChartCard
                    
                    // Metric Selector
                    metricSelector
                    
                    // Stats Summary
                    statsSummaryCard
                    
                    // Correlations (if available)
                    if !viewModel.correlations.isEmpty {
                        correlationsSection
                    }
                }
                .padding(.horizontal, ZeepSpacing.screenPadding)
                .padding(.bottom, ZeepSpacing.xxxl)
            }
            .background(Color.backgroundGradient)
            .navigationTitle("زمان‌بندی")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.refresh(period: selectedPeriod, metric: selectedMetric)
            }
        }
        .rtlLayout()
        .task {
            await viewModel.loadData(period: selectedPeriod, metric: selectedMetric)
        }
    }
    
    // MARK: - Period Selector
    
    private var periodSelector: some View {
        HStack(spacing: ZeepSpacing.sm) {
            ForEach(TimePeriod.allCases) { period in
                periodButton(period)
            }
        }
        .padding(ZeepSpacing.xs)
        .background(
            RoundedRectangle(cornerRadius: ZeepRadius.md)
                .fill(Color.zeepCharcoal.opacity(0.5))
        )
    }
    
    private func periodButton(_ period: TimePeriod) -> some View {
        Button(action: {
            withAnimation(ZeepAnimation.quick) {
                selectedPeriod = period
                ZeepHaptics.selection()
            }
            Task {
                await viewModel.loadData(period: period, metric: selectedMetric)
            }
        }) {
            Text(period.title)
                .font(.zeepBodySmall)
                .foregroundColor(selectedPeriod == period ? .zeepWhite : .zeepSoftGrey)
                .padding(.horizontal, ZeepSpacing.md)
                .padding(.vertical, ZeepSpacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: ZeepRadius.sm)
                        .fill(selectedPeriod == period ? Color.zeepPurple : Color.clear)
                )
        }
    }
    
    // MARK: - Main Chart
    
    private var mainChartCard: some View {
        LiquidGlassCard(style: .prominent) {
            VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                // Chart Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedMetric.persianName)
                            .font(.zeepHeadlineSmall)
                            .foregroundColor(.zeepWhite)
                        
                        Text(viewModel.currentValue)
                            .font(.zeepNumericLarge)
                            .foregroundColor(.zeepPurple)
                    }
                    
                    Spacer()
                    
                    // Trend indicator
                    if let trend = viewModel.trend {
                        trendBadge(trend)
                    }
                }
                
                // Chart
                if !viewModel.chartData.isEmpty {
                    Chart {
                        ForEach(viewModel.chartData) { dataPoint in
                            LineMark(
                                x: .value("Time", dataPoint.date),
                                y: .value("Value", dataPoint.value)
                            )
                            .foregroundStyle(Color.zeepPurple)
                            .interpolationMethod(.catmullRom)
                            
                            AreaMark(
                                x: .value("Time", dataPoint.date),
                                y: .value("Value", dataPoint.value)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.zeepPurple.opacity(0.3),
                                        Color.zeepPurple.opacity(0.0)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .interpolationMethod(.catmullRom)
                        }
                    }
                    .frame(height: 200)
                    .chartXAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.zeepSoftGrey.opacity(0.2))
                            AxisValueLabel()
                                .foregroundStyle(Color.zeepSoftGrey)
                                .font(.zeepCaptionSmall)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.zeepSoftGrey.opacity(0.2))
                            AxisValueLabel()
                                .foregroundStyle(Color.zeepSoftGrey)
                                .font(.zeepCaptionSmall)
                        }
                    }
                } else {
                    emptyChartPlaceholder
                }
            }
        }
    }
    
    private var emptyChartPlaceholder: some View {
        VStack(spacing: ZeepSpacing.md) {
            Image(systemName: "chart.xyaxis.line")
                .font(.system(size: 48))
                .foregroundColor(.zeepSoftGrey.opacity(0.5))
            
            Text("داده‌ای موجود نیست")
                .font(.zeepBodyMedium)
                .foregroundColor(.zeepSoftGrey)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
    }
    
    private func trendBadge(_ trend: TrendDirection) -> some View {
        HStack(spacing: 4) {
            Image(systemName: trend.icon)
                .font(.system(size: 12, weight: .semibold))
            
            Text(trend.text)
                .font(.zeepCaptionSmall)
        }
        .foregroundColor(trend.color)
        .padding(.horizontal, ZeepSpacing.sm)
        .padding(.vertical, ZeepSpacing.xs)
        .background(
            Capsule()
                .fill(trend.color.opacity(0.15))
        )
    }
    
    // MARK: - Metric Selector
    
    private var metricSelector: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("انتخاب متریک")
                .font(.zeepHeadlineSmall)
                .foregroundColor(.zeepWhite)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ZeepSpacing.sm) {
                    ForEach(viewModel.availableMetrics, id: \.self) { metric in
                        metricChip(metric)
                    }
                }
            }
        }
    }
    
    private func metricChip(_ metric: HealthMetricType) -> some View {
        Button(action: {
            withAnimation(ZeepAnimation.quick) {
                selectedMetric = metric
                ZeepHaptics.selection()
            }
            Task {
                await viewModel.loadData(period: selectedPeriod, metric: metric)
            }
        }) {
            HStack(spacing: ZeepSpacing.xs) {
                Image(systemName: metric.icon)
                    .font(.system(size: 16))
                
                Text(metric.persianName)
                    .font(.zeepBodySmall)
            }
            .foregroundColor(selectedMetric == metric ? .zeepWhite : .zeepSoftGrey)
            .padding(.horizontal, ZeepSpacing.md)
            .padding(.vertical, ZeepSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: ZeepRadius.pill)
                    .fill(selectedMetric == metric ? Color.zeepPurple : Color.zeepCharcoal.opacity(0.5))
            )
        }
    }
    
    // MARK: - Stats Summary
    
    private var statsSummaryCard: some View {
        LiquidGlassCard(style: .standard) {
            VStack(spacing: ZeepSpacing.md) {
                Text("خلاصه آماری")
                    .font(.zeepHeadlineSmall)
                    .foregroundColor(.zeepWhite)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                HStack(spacing: ZeepSpacing.lg) {
                    statItem(title: "میانگین", value: viewModel.avgValue, icon: "chart.bar.fill")
                    statItem(title: "حداقل", value: viewModel.minValue, icon: "arrow.down.circle.fill")
                    statItem(title: "حداکثر", value: viewModel.maxValue, icon: "arrow.up.circle.fill")
                }
            }
        }
    }
    
    private func statItem(title: String, value: String, icon: String) -> some View {
        VStack(spacing: ZeepSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.zeepPurple)
            
            Text(value)
                .font(.zeepNumericMedium)
                .foregroundColor(.zeepWhite)
            
            Text(title)
                .font(.zeepCaptionSmall)
                .foregroundColor(.zeepSoftGrey)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Correlations
    
    private var correlationsSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("همبستگی‌ها")
                .font(.zeepHeadlineSmall)
                .foregroundColor(.zeepWhite)
            
            VStack(spacing: ZeepSpacing.sm) {
                ForEach(viewModel.correlations) { correlation in
                    correlationCard(correlation)
                }
            }
        }
    }
    
    private func correlationCard(_ correlation: CorrelationData) -> some View {
        LiquidGlassCard(style: .subtle) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(correlation.title)
                        .font(.zeepBodyMedium)
                        .foregroundColor(.zeepWhite)
                    
                    Text(correlation.description)
                        .font(.zeepCaptionMedium)
                        .foregroundColor(.zeepSoftGrey)
                }
                
                Spacer()
                
                Text(correlation.strength)
                    .font(.zeepBodySmall)
                    .foregroundColor(.zeepPurple)
            }
        }
    }
}

// MARK: - Time Period Enum

enum TimePeriod: String, CaseIterable, Identifiable {
    case day = "day"
    case week = "week"
    case month = "month"
    case year = "year"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .day: return "روز"
        case .week: return "هفته"
        case .month: return "ماه"
        case .year: return "سال"
        }
    }
}

// MARK: - Trend Direction

enum TrendDirection {
    case up
    case down
    case stable
    
    var icon: String {
        switch self {
        case .up: return "arrow.up.right"
        case .down: return "arrow.down.right"
        case .stable: return "arrow.right"
        }
    }
    
    var text: String {
        switch self {
        case .up: return "افزایش"
        case .down: return "کاهش"
        case .stable: return "ثابت"
        }
    }
    
    var color: Color {
        switch self {
        case .up: return .zeepSuccess
        case .down: return .zeepError
        case .stable: return .zeepSoftGrey
        }
    }
}

// MARK: - Chart Data Point

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

// MARK: - Correlation Data

struct CorrelationData: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let strength: String
}

// MARK: - Preview

#Preview {
    TimelineView()
}
