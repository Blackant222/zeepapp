//
//  ActionPlanView.swift
//  zeep
//
//  Action Plan View
//  Displays and manages daily action items
//

import SwiftUI
import SwiftData

// MARK: - Action Plan View

struct ActionPlanView: View {
    // MARK: - Properties
    
    @StateObject private var viewModel = ActionPlanViewModel()
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ZeepSpacing.xl) {
                    // Header with progress
                    headerSection
                    
                    // Action Items
                    if let plan = viewModel.todaysPlan {
                        actionItemsList(plan)
                    } else {
                        emptyState
                    }
                }
                .padding(.horizontal, ZeepSpacing.screenPadding)
                .padding(.bottom, ZeepSpacing.xxxl)
            }
            .background(Color.backgroundGradient)
            .navigationTitle("برنامه روزانه")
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
            await viewModel.loadTodaysPlan()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        LiquidGlassCard(style: .prominent) {
            VStack(spacing: ZeepSpacing.md) {
                // Progress Ring
                ZStack {
                    Circle()
                        .stroke(Color.zeepPurple.opacity(0.2), lineWidth: 12)
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .trim(from: 0, to: viewModel.completionProgress)
                        .stroke(
                            Color.zeepPurple,
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(-90))
                        .animation(ZeepAnimation.smooth, value: viewModel.completionProgress)
                    
                    VStack(spacing: 4) {
                        Text("\(Int(viewModel.completionProgress * 100))%")
                            .font(.zeepNumericLarge)
                            .foregroundColor(.zeepWhite)
                        
                        Text("تکمیل شده")
                            .font(.zeepCaptionMedium)
                            .foregroundColor(.zeepSoftGrey)
                    }
                }
                
                // Stats
                HStack(spacing: ZeepSpacing.xl) {
                    statItem(
                        value: "\(viewModel.completedCount)",
                        label: "انجام شده",
                        color: .zeepSuccess
                    )
                    
                    statItem(
                        value: "\(viewModel.remainingCount)",
                        label: "باقی‌مانده",
                        color: .zeepWarning
                    )
                    
                    statItem(
                        value: "\(viewModel.totalCount)",
                        label: "کل",
                        color: .zeepInfo
                    )
                }
            }
        }
    }
    
    private func statItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(PersianNumberFormatter.toPersian(value))
                .font(.zeepNumericMedium)
                .foregroundColor(color)
            
            Text(label)
                .font(.zeepCaptionSmall)
                .foregroundColor(.zeepSoftGrey)
        }
    }
    
    // MARK: - Action Items List
    
    private func actionItemsList(_ plan: ActionPlan) -> some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text(plan.title)
                .font(.zeepHeadlineMedium)
                .foregroundColor(.zeepWhite)
            
            if let description = plan.planDescription {
                Text(description)
                    .font(.zeepBodySmall)
                    .foregroundColor(.zeepSoftGrey)
            }
            
            VStack(spacing: ZeepSpacing.md) {
                ForEach(Array(plan.items.enumerated()), id: \.element.id) { index, item in
                    actionItemCard(item, index: index)
                }
            }
        }
    }
    
    private func actionItemCard(_ item: ActionItem, index: Int) -> some View {
        LiquidGlassCard(style: item.completed ? .subtle : .standard) {
            HStack(spacing: ZeepSpacing.md) {
                // Checkbox
                Button(action: {
                    viewModel.toggleItemCompletion(at: index)
                }) {
                    ZStack {
                        Circle()
                            .stroke(item.completed ? Color.zeepSuccess : Color.zeepSoftGrey, lineWidth: 2)
                            .frame(width: 28, height: 28)
                        
                        if item.completed {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.zeepSuccess)
                        }
                    }
                }
                
                // Content
                VStack(alignment: .leading, spacing: ZeepSpacing.xs) {
                    HStack {
                        Text(item.title)
                            .font(.zeepBodyMedium)
                            .foregroundColor(item.completed ? .zeepSoftGrey : .zeepWhite)
                            .strikethrough(item.completed)
                        
                        Spacer()
                        
                        // Priority badge
                        priorityBadge(item.priority)
                    }
                    
                    if let description = item.description {
                        Text(description)
                            .font(.zeepCaptionMedium)
                            .foregroundColor(.zeepSoftGrey)
                            .lineLimit(2)
                    }
                    
                    // Meta info
                    HStack(spacing: ZeepSpacing.sm) {
                        // Time
                        if let scheduledTime = item.scheduledTime {
                            metaChip(
                                icon: "clock",
                                text: formatTime(scheduledTime)
                            )
                        }
                        
                        // Duration
                        if let duration = item.duration {
                            metaChip(
                                icon: "timer",
                                text: "\(duration) دقیقه"
                            )
                        }
                        
                        // Difficulty
                        metaChip(
                            icon: item.difficulty.icon,
                            text: item.difficulty.persianName
                        )
                    }
                }
            }
        }
        .opacity(item.completed ? 0.7 : 1.0)
    }
    
    private func priorityBadge(_ priority: ActionPriority) -> some View {
        Text(priority.persianName)
            .font(.zeepCaptionSmall)
            .foregroundColor(Color(priority.color))
            .padding(.horizontal, ZeepSpacing.xs)
            .padding(.vertical, 2)
            .background(
                Capsule()
                    .fill(Color(priority.color).opacity(0.15))
            )
    }
    
    private func metaChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10))
            Text(text)
                .font(.zeepCaptionSmall)
        }
        .foregroundColor(.zeepSoftGrey)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: ZeepSpacing.lg) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 64))
                .foregroundColor(.zeepSoftGrey.opacity(0.5))
            
            Text("برنامه‌ای موجود نیست")
                .font(.zeepHeadlineMedium)
                .foregroundColor(.zeepWhite)
            
            Text("برنامه روزانه شما بر اساس بینش‌های هوش مصنوعی ایجاد می‌شود")
                .font(.zeepBodySmall)
                .foregroundColor(.zeepSoftGrey)
                .multilineTextAlignment(.center)
                .padding(.horizontal, ZeepSpacing.xl)
            
            ZeepButton(
                "ایجاد برنامه",
                icon: "plus.circle.fill",
                style: .primary,
                size: .large
            ) {
                Task {
                    await viewModel.generateNewPlan()
                }
            }
            .padding(.top, ZeepSpacing.md)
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
    ActionPlanView()
        .modelContainer(for: [
            ActionPlan.self,
            Insight.self,
            UserProfile.self
        ], inMemory: true)
}
