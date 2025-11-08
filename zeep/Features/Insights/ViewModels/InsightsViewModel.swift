//
//  InsightsViewModel.swift
//  zeep
//
//  Insights View Model
//  Manages AI insights data and filtering
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Insights View Model

@MainActor
class InsightsViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var allInsights: [Insight] = []
    @Published var filteredInsights: [Insight] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    // MARK: - Dependencies
    
    private let apiService = APIService.shared
    private let authService = AuthService.shared
    private let openRouterService = OpenRouterService.shared
    
    // MARK: - Public Methods
    
    func loadInsights() async {
        isLoading = true
        defer { isLoading = false }
        
        guard let userId = authService.currentUser?.id else {
            error = NSError(domain: "InsightsViewModel", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
            return
        }
        
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .weekOfYear, value: -4, to: endDate)!
        
        do {
            // Fetch insights from API
            let insights = try await apiService.generateInsights(
                userId: userId,
                healthData: []
            )
            allInsights = insights
            filteredInsights = allInsights
        } catch {
            // If API fails, use mock insights as fallback
            allInsights = Insight.mockInsights(count: 8, userId: userId)
            filteredInsights = allInsights
            self.error = error
        }
    }
    
    func refresh() async {
        await loadInsights()
    }
    
    func filterInsights(category: InsightCategory?, severity: InsightSeverity?) {
        var filtered = allInsights
        
        if let category = category {
            filtered = filtered.filter { $0.categoryEnum == category }
        }
        
        if let severity = severity {
            filtered = filtered.filter { $0.severityEnum == severity }
        }
        
        filteredInsights = filtered
    }
    
    func acknowledgeInsight(_ insight: Insight) {
        ZeepHaptics.success()
        insight.acknowledge()
        
        // Update UI
        objectWillChange.send()
    }
    
    func dismissInsight(_ insight: Insight) {
        ZeepHaptics.light()
        insight.dismiss()
        
        // Remove from list
        if let index = allInsights.firstIndex(where: { $0.id == insight.id }) {
            allInsights.remove(at: index)
        }
        if let index = filteredInsights.firstIndex(where: { $0.id == insight.id }) {
            filteredInsights.remove(at: index)
        }
    }
    
    func rateInsight(_ insight: Insight, rating: Int) {
        insight.rate(rating)
        objectWillChange.send()
    }
    
    func showInsightDetail(_ insight: Insight) {
        // TODO: Navigate to detail view
        print("Showing detail for: \(insight.title)")
    }
    
    func createActionPlanFromInsight(_ insight: Insight) {
        // TODO: Create action plan
        print("Creating action plan from: \(insight.title)")
    }
}
