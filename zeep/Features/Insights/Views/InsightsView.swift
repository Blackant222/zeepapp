//
//  InsightsView.swift
//  zeep
//
//  Insights View
//  Displays AI-generated health insights
//

import SwiftUI
import SwiftData

// MARK: - Insights View

struct InsightsView: View {
    // MARK: - Properties
    
    @StateObject private var viewModel = InsightsViewModel()
    @State private var selectedCategory: InsightCategory? = nil
    @State private var selectedSeverity: InsightSeverity? = nil
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ZeepSpacing.xl) {
                    // Filters
                    filtersSection
                    
                    // Insights List
                    if viewModel.filteredInsights.isEmpty {
                        emptyState
                    } else {
                        insightsList
                    }
                }
                .padding(.horizontal, ZeepSpacing.screenPadding)
                .padding(.bottom, ZeepSpacing.xxxl)
            }
            .background(Color.backgroundGradient)
            .navigationTitle("بینش‌ها")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    refreshButton
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
        .rtlLayout()
        .task {
            await viewModel.loadInsights()
        }
    }
    
    // MARK: - Filters Section
    
    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("فیلترها")
                .font(.zeepHeadlineSmall)
                .foregroundColor(.zeepWhite)
            
            // Category Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ZeepSpacing.sm) {
                    filterChip(
                        title: "همه",
                        isSelected: selectedCategory == nil
                    ) {
                        selectedCategory = nil
                        viewModel.filterInsights(category: nil, severity: selectedSeverity)
                    }
                    
                    ForEach(InsightCategory.allCases, id: \.self) { category in
                        filterChip(
                            title: category.persianName,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = category
                            viewModel.filterInsights(category: category, severity: selectedSeverity)
                        }
                    }
                }
            }
            
            // Severity Filter
            HStack(spacing: ZeepSpacing.sm) {
                ForEach(InsightSeverity.allCases, id: \.self) { severity in
                    severityChip(severity)
                }
            }
        }
    }
    
    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            ZeepHaptics.selection()
            action()
        }) {
            Text(title)
                .font(.zeepBodySmall)
                .foregroundColor(isSelected ? .zeepWhite : .zeepSoftGrey)
                .padding(.horizontal, ZeepSpacing.md)
                .padding(.vertical, ZeepSpacing.sm)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.zeepPurple : Color.zeepCharcoal.opacity(0.5))
                )
        }
    }
    
    private func severityChip(_ severity: InsightSeverity) -> some View {
        Button(action: {
            ZeepHaptics.selection()
            if selectedSeverity == severity {
                selectedSeverity = nil
            } else {
                selectedSeverity = severity
            }
            viewModel.filterInsights(category: selectedCategory, severity: selectedSeverity)
        }) {
            HStack(spacing: 4) {
                Circle()
                    .fill(Color(severity.color))
                    .frame(width: 8, height: 8)
                
                Text(severity.persianName)
                    .font(.zeepCaptionMedium)
            }
            .foregroundColor(selectedSeverity == severity ? .zeepWhite : .zeepSoftGrey)
            .padding(.horizontal, ZeepSpacing.sm)
            .padding(.vertical, ZeepSpacing.xs)
            .background(
                Capsule()
                    .fill(selectedSeverity == severity ? Color(severity.color).opacity(0.2) : Color.clear)
                    .overlay(
                        Capsule()
                            .stroke(Color(severity.color).opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Insights List
    
    private var insightsList: some View {
        VStack(spacing: ZeepSpacing.md) {
            ForEach(viewModel.filteredInsights) { insight in
                insightCard(insight)
            }
        }
    }
    
    private func insightCard(_ insight: Insight) -> some View {
        AnimatedGlassCard(style: .standard, action: {
            viewModel.showInsightDetail(insight)
        }) {
            VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                // Header
                HStack {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color(insight.severityEnum.color).opacity(0.2))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: insight.insightTypeEnum?.icon ?? "info.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(insight.severityEnum.color))
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(insight.title)
                            .font(.zeepHeadlineSmall)
                            .foregroundColor(.zeepWhite)
                        
                        HStack(spacing: ZeepSpacing.xs) {
                            Text(insight.categoryEnum.persianName)
                                .font(.zeepCaptionSmall)
                                .foregroundColor(.zeepSoftGrey)
                            
                            Text("•")
                                .foregroundColor(.zeepSoftGrey)
                            
                            Text("\(Int(insight.confidence * 100))% اطمینان")
                                .font(.zeepCaptionSmall)
                                .foregroundColor(.zeepSoftGrey)
                        }
                    }
                    
                    Spacer()
                }
                
                // Explanation
                Text(insight.explanation)
                    .font(.zeepBodySmall)
                    .foregroundColor(.zeepSoftGrey)
                    .lineLimit(3)
                
                // Actions
                HStack(spacing: ZeepSpacing.sm) {
                    if !insight.acknowledged {
                        Button(action: {
                            viewModel.acknowledgeInsight(insight)
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle")
                                Text("متوجه شدم")
                            }
                            .font(.zeepCaptionMedium)
                            .foregroundColor(.zeepPurple)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        viewModel.showInsightDetail(insight)
                    }) {
                        HStack(spacing: 4) {
                            Text("جزئیات")
                            Image(systemName: RTLHelper.chevronIcon(direction: .forward))
                        }
                        .font(.zeepCaptionMedium)
                        .foregroundColor(.zeepPurple)
                    }
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: ZeepSpacing.lg) {
            Image(systemName: "lightbulb.slash")
                .font(.system(size: 64))
                .foregroundColor(.zeepSoftGrey.opacity(0.5))
            
            Text("بینشی موجود نیست")
                .font(.zeepHeadlineMedium)
                .foregroundColor(.zeepWhite)
            
            Text("با جمع‌آوری داده‌های بیشتر، بینش‌های شخصی‌سازی شده برای شما ایجاد می‌شود")
                .font(.zeepBodySmall)
                .foregroundColor(.zeepSoftGrey)
                .multilineTextAlignment(.center)
                .padding(.horizontal, ZeepSpacing.xl)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, ZeepSpacing.xxxl)
    }
    
    // MARK: - Refresh Button
    
    private var refreshButton: some View {
        Button(action: {
            Task {
                await viewModel.refresh()
            }
        }) {
            Image(systemName: "arrow.clockwise")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.zeepPurple)
        }
    }
}

// MARK: - Preview

#Preview {
    InsightsView()
        .modelContainer(for: [
            Insight.self,
            UserProfile.self
        ], inMemory: true)
}
