//
//  HomeView.swift
//  zeep
//
//  Home Dashboard View
//  Main screen showing health metrics, insights, and daily plan
//

import SwiftUI
import SwiftData

// MARK: - Home View

struct HomeView: View {
    // MARK: - Properties
    
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = HomeViewModel()
    @StateObject private var localeManager = LocaleManager.shared
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ZeepSpacing.xl) {
                    // Header
                    headerSection
                    
                    // Nudge Banner (if available)
                    if let nudge = viewModel.currentNudge {
                        nudgeBanner(nudge)
                    }
                    
                    // Health Metrics Carousel
                    healthMetricsCarousel
                    
                    // Today's Summary
                    todaySummarySection
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // Recent Insights Preview
                    if !viewModel.recentInsights.isEmpty {
                        recentInsightsSection
                    }
                }
                .padding(.horizontal, ZeepSpacing.screenPadding)
                .padding(.bottom, ZeepSpacing.xxxl)
            }
            .background(Color.backgroundGradient)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    greetingText
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    notificationButton
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
        .rtlLayout()
        .task {
            await viewModel.loadData()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.sm) {
            Text(viewModel.greeting)
                .font(.zeepDisplayLarge)
                .foregroundColor(.zeepWhite)
            
            Text(viewModel.currentDate)
                .font(.zeepBodyMedium)
                .foregroundColor(.zeepSoftGrey)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var greetingText: some View {
        Text(viewModel.greeting)
            .font(.zeepHeadlineMedium)
            .foregroundColor(.zeepWhite)
    }
    
    private var notificationButton: some View {
        ZeepIconButton(
            icon: "bell.fill",
            style: .glass,
            size: .medium
        ) {
            // TODO: Show notifications
        }
    }
    
    // MARK: - Nudge Banner
    
    private func nudgeBanner(_ nudge: NudgeData) -> some View {
        NudgeBannerGlassCard(
            icon: nudge.icon,
            title: nudge.title,
            message: nudge.message,
            actionTitle: nudge.actionTitle
        ) {
            viewModel.handleNudgeAction(nudge)
        }
    }
    
    // MARK: - Health Metrics Carousel
    
    private var healthMetricsCarousel: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("وضعیت سلامتی")
                .font(.zeepHeadlineMedium)
                .foregroundColor(.zeepWhite)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ZeepSpacing.md) {
                    ForEach(viewModel.healthMetrics) { metric in
                        HealthMetricGlassCard(
                            icon: metric.icon,
                            title: metric.title,
                            value: metric.value,
                            unit: metric.unit,
                            trend: metric.trend,
                            color: metric.color
                        )
                        .frame(width: 160)
                    }
                }
            }
        }
    }
    
    // MARK: - Today's Summary
    
    private var todaySummarySection: some View {
        LiquidGlassCard(style: .standard) {
            VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                Text("خلاصه امروز")
                    .font(.zeepHeadlineSmall)
                    .foregroundColor(.zeepWhite)
                
                // Activity Rings
                HStack(spacing: ZeepSpacing.xl) {
                    activityRing(
                        title: "حرکت",
                        value: viewModel.moveProgress,
                        color: .zeepError
                    )
                    
                    activityRing(
                        title: "ورزش",
                        value: viewModel.exerciseProgress,
                        color: .zeepSuccess
                    )
                    
                    activityRing(
                        title: "ایستادن",
                        value: viewModel.standProgress,
                        color: .zeepInfo
                    )
                }
                
                Divider()
                    .background(Color.zeepSoftGrey.opacity(0.3))
                
                // Stats
                VStack(spacing: ZeepSpacing.sm) {
                    statRow(
                        icon: "figure.walk",
                        title: "قدم‌ها",
                        value: viewModel.todaySteps
                    )
                    
                    statRow(
                        icon: "heart.fill",
                        title: "میانگین ضربان قلب",
                        value: viewModel.avgHeartRate
                    )
                    
                    statRow(
                        icon: "bed.double.fill",
                        title: "خواب دیشب",
                        value: viewModel.lastNightSleep
                    )
                }
            }
        }
    }
    
    private func activityRing(title: String, value: Double, color: Color) -> some View {
        VStack(spacing: ZeepSpacing.xs) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 8)
                    .frame(width: 60, height: 60)
                
                Circle()
                    .trim(from: 0, to: value)
                    .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                
                Text("\(Int(value * 100))%")
                    .font(.zeepCaptionMedium)
                    .foregroundColor(.zeepWhite)
            }
            
            Text(title)
                .font(.zeepCaptionSmall)
                .foregroundColor(.zeepSoftGrey)
        }
    }
    
    private func statRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.zeepPurple)
                .frame(width: 24)
            
            Text(title)
                .font(.zeepBodySmall)
                .foregroundColor(.zeepSoftGrey)
            
            Spacer()
            
            Text(value)
                .font(.zeepBodyMedium)
                .foregroundColor(.zeepWhite)
        }
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("اقدامات سریع")
                .font(.zeepHeadlineMedium)
                .foregroundColor(.zeepWhite)
            
            HStack(spacing: ZeepSpacing.md) {
                quickActionButton(
                    icon: "wind",
                    title: "تنفس",
                    color: .zeepPurple
                ) {
                    viewModel.startBreathingExercise()
                }
                
                quickActionButton(
                    icon: "figure.walk",
                    title: "پیاده‌روی",
                    color: .zeepSuccess
                ) {
                    viewModel.startWalking()
                }
                
                quickActionButton(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "آمار",
                    color: .zeepInfo
                ) {
                    viewModel.showStats()
                }
            }
        }
    }
    
    private func quickActionButton(
        icon: String,
        title: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        AnimatedGlassCard(style: .compact, action: action) {
            VStack(spacing: ZeepSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.zeepCaptionMedium)
                    .foregroundColor(.zeepWhite)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, ZeepSpacing.md)
        }
    }
    
    // MARK: - Recent Insights
    
    private var recentInsightsSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            HStack {
                Text("بینش‌های اخیر")
                    .font(.zeepHeadlineMedium)
                    .foregroundColor(.zeepWhite)
                
                Spacer()
                
                Button(action: {
                    viewModel.showAllInsights()
                }) {
                    HStack(spacing: 4) {
                        Text("همه")
                            .font(.zeepBodySmall)
                        Image(systemName: RTLHelper.chevronIcon(direction: .forward))
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.zeepPurple)
                }
            }
            
            VStack(spacing: ZeepSpacing.sm) {
                ForEach(viewModel.recentInsights.prefix(3)) { insight in
                    insightCard(insight)
                }
            }
        }
    }
    
    private func insightCard(_ insight: Insight) -> some View {
        AnimatedGlassCard(style: .subtle, action: {
            viewModel.showInsightDetail(insight)
        }) {
            HStack(spacing: ZeepSpacing.md) {
                // Icon
                Image(systemName: insight.insightTypeEnum?.icon ?? "info.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(insight.severityEnum.color))
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(insight.title)
                        .font(.zeepBodyMedium)
                        .foregroundColor(.zeepWhite)
                        .lineLimit(1)
                    
                    Text(insight.explanation)
                        .font(.zeepCaptionMedium)
                        .foregroundColor(.zeepSoftGrey)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: RTLHelper.chevronIcon(direction: .forward))
                    .font(.system(size: 14))
                    .foregroundColor(.zeepSoftGrey)
            }
        }
    }
}

// MARK: - Nudge Data Model

struct NudgeData: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void
}

// MARK: - Health Metric Display Model

struct HealthMetricDisplay: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let value: String
    let unit: String
    let trend: HealthMetricGlassCard.TrendDirection?
    let color: Color
}

// MARK: - Preview

#Preview {
    HomeView()
        .modelContainer(for: [
            HealthSample.self,
            UserProfile.self,
            Insight.self,
            ActionPlan.self
        ], inMemory: true)
}
