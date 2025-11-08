//
//  TabBarView.swift
//  zeep
//
//  Main Tab Bar Navigation
//  Connects all primary app screens
//

import SwiftUI

// MARK: - Tab Bar View

struct TabBarView: View {
    // MARK: - Properties
    
    @State private var selectedTab: Tab = .home
    
    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab Content
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(Tab.home)
                
                TimelineView()
                    .tag(Tab.timeline)
                
                InsightsView()
                    .tag(Tab.insights)
                
                ActionPlanView()
                    .tag(Tab.plan)
                
                ProfileView()
                    .tag(Tab.profile)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Custom Tab Bar
            customTabBar
        }
        .ignoresSafeArea(.keyboard)
    }
    
    // MARK: - Custom Tab Bar
    
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, ZeepSpacing.md)
        .padding(.vertical, ZeepSpacing.sm)
        .background(
            ZStack {
                // Glass background
                RoundedRectangle(cornerRadius: ZeepRadius.xl)
                    .fill(Color.zeepCharcoal.opacity(0.7))
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: ZeepRadius.xl)
                    )
                
                // Top highlight
                RoundedRectangle(cornerRadius: ZeepRadius.xl)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.zeepWhite.opacity(0.15),
                                Color.zeepWhite.opacity(0.05)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            }
        )
        .shadow(
            color: Color.zeepBlack.opacity(0.3),
            radius: 20,
            x: 0,
            y: 10
        )
        .padding(.horizontal, ZeepSpacing.lg)
        .padding(.bottom, ZeepSpacing.md)
    }
    
    private func tabButton(for tab: Tab) -> some View {
        Button(action: {
            withAnimation(ZeepAnimation.quick) {
                selectedTab = tab
                ZeepHaptics.selection()
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: selectedTab == tab ? tab.selectedIcon : tab.icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(selectedTab == tab ? .zeepPurple : .zeepSoftGrey)
                
                Text(tab.title)
                    .font(.zeepCaptionSmall)
                    .foregroundColor(selectedTab == tab ? .zeepPurple : .zeepSoftGrey)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, ZeepSpacing.xs)
            .background(
                RoundedRectangle(cornerRadius: ZeepRadius.md)
                    .fill(selectedTab == tab ? Color.zeepPurple.opacity(0.15) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tab Enum

enum Tab: String, CaseIterable, Identifiable {
    case home
    case timeline
    case insights
    case plan
    case profile
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .home: return "خانه"
        case .timeline: return "زمان‌بندی"
        case .insights: return "بینش‌ها"
        case .plan: return "برنامه"
        case .profile: return "پروفایل"
        }
    }
    
    var icon: String {
        switch self {
        case .home: return "house"
        case .timeline: return "chart.xyaxis.line"
        case .insights: return "lightbulb"
        case .plan: return "list.bullet.clipboard"
        case .profile: return "person"
        }
    }
    
    var selectedIcon: String {
        switch self {
        case .home: return "house.fill"
        case .timeline: return "chart.xyaxis.line"
        case .insights: return "lightbulb.fill"
        case .plan: return "list.bullet.clipboard.fill"
        case .profile: return "person.fill"
        }
    }
}

// MARK: - Preview

#Preview {
    TabBarView()
        .modelContainer(for: [
            HealthSample.self,
            UserProfile.self,
            Insight.self,
            ActionPlan.self,
            DerivedFeature.self
        ], inMemory: true)
}
