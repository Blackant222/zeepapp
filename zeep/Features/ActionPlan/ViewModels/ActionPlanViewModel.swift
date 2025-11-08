//
//  ActionPlanViewModel.swift
//  zeep
//
//  Action Plan View Model
//  Manages daily action plan data and completion tracking
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Action Plan View Model

@MainActor
class ActionPlanViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var todaysPlan: ActionPlan?
    @Published var completionProgress: Double = 0.0
    @Published var completedCount: Int = 0
    @Published var remainingCount: Int = 0
    @Published var totalCount: Int = 0
    @Published var isLoading = false
    @Published var error: Error?
    
    // MARK: - Dependencies
    
    private let apiService = APIService.shared
    private let authService = AuthService.shared
    private let openRouterService = OpenRouterService.shared
    
    // MARK: - Public Methods
    
    func loadTodaysPlan() async {
        isLoading = true
        defer { isLoading = false }
        
        guard let userId = authService.currentUser?.id else {
            // Use mock data if not authenticated
            todaysPlan = ActionPlan.mock(userId: "current_user", date: Date())
            updateStats()
            return
        }
        
        let endDate = Date()
        let startDate = Calendar.current.startOfDay(for: endDate)
        
        do {
            // Fetch action plan from API
            let plan = try await apiService.getActionPlan(
                userId: userId,
                date: endDate
            )
            todaysPlan = plan
            updateStats()
        } catch {
            // If API fails, use mock plan as fallback
            todaysPlan = ActionPlan.mock(userId: userId, date: Date())
            updateStats()
            self.error = error
        }
    }
    
    func refresh() async {
        await loadTodaysPlan()
    }
    
    func toggleItemCompletion(at index: Int) {
        guard let plan = todaysPlan else { return }
        
        ZeepHaptics.medium()
        
        if plan.items[index].completed {
            plan.uncompleteItem(at: index)
        } else {
            plan.completeItem(at: index)
            ZeepHaptics.success()
        }
        
        updateStats()
        objectWillChange.send()
    }
    
    func skipItem(at index: Int, reason: String? = nil) {
        guard let plan = todaysPlan else { return }
        
        ZeepHaptics.light()
        
        var items = plan.items
        items[index].skip(reason: reason)
        plan.items = items
        
        updateStats()
        objectWillChange.send()
    }
    
    func generateNewPlan() async {
        isLoading = true
        defer { isLoading = false }
        
        guard let userId = authService.currentUser?.id else {
            // Use mock data if not authenticated
            todaysPlan = ActionPlan.mock(userId: "current_user", date: Date())
            updateStats()
            ZeepHaptics.success()
            return
        }
        
        let endDate = Date()
        
        do {
            // Generate new plan using AI
            let plan = try await apiService.generateActionPlan(
                userId: userId,
                date: endDate
            )
            todaysPlan = plan
            updateStats()
            
            ZeepHaptics.success()
        } catch {
            // If API fails, use mock plan as fallback
            todaysPlan = ActionPlan.mock(userId: userId, date: Date())
            updateStats()
            self.error = error
        }
    }
    
    // MARK: - Private Methods
    
    private func updateStats() {
        guard let plan = todaysPlan else {
            completionProgress = 0
            completedCount = 0
            remainingCount = 0
            totalCount = 0
            return
        }
        
        totalCount = plan.totalItemsCount
        completedCount = plan.completedItemsCount
        remainingCount = totalCount - completedCount
        completionProgress = plan.completionPercentage / 100.0
    }
}
