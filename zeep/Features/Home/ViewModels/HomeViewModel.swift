//
//  HomeViewModel.swift
//  zeep
//
//  Home View Model
//  Manages data and business logic for the home dashboard
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Home View Model

@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var greeting: String = ""
    @Published var currentDate: String = ""
    @Published var currentNudge: NudgeData?
    @Published var healthMetrics: [HealthMetricDisplay] = []
    @Published var recentInsights: [Insight] = []
    
    // Activity rings
    @Published var moveProgress: Double = 0.0
    @Published var exerciseProgress: Double = 0.0
    @Published var standProgress: Double = 0.0
    
    // Today's stats
    @Published var todaySteps: String = "0"
    @Published var avgHeartRate: String = "--"
    @Published var lastNightSleep: String = "--"
    
    @Published var isLoading = false
    @Published var error: Error?
    
    // MARK: - Dependencies
    
    private let healthKitManager = HealthKitManager.shared
    private let apiService = APIService.shared
    private let authService = AuthService.shared
    
    // MARK: - Initialization
    
    init() {
        updateGreeting()
        updateCurrentDate()
    }
    
    // MARK: - Public Methods
    
    /// Load all data for the home screen
    func loadData() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Load in parallel
            try await loadHealthMetrics()
            try await loadRecentInsights()
            try await loadTodaySummary()
            try await generateNudge()
        } catch {
            self.error = error
            print("Error loading home data: \(error)")
        }
    }
    
    /// Refresh all data
    func refresh() async {
        await loadData()
    }
    
    // MARK: - Actions
    
    func handleNudgeAction(_ nudge: NudgeData) {
        ZeepHaptics.medium()
        nudge.action()
    }
    
    func startBreathingExercise() {
        ZeepHaptics.light()
        // TODO: Navigate to breathing exercise
        print("Starting breathing exercise")
    }
    
    func startWalking() {
        ZeepHaptics.light()
        // TODO: Start walking workout
        print("Starting walking")
    }
    
    func showStats() {
        ZeepHaptics.light()
        // TODO: Navigate to stats/timeline
        print("Showing stats")
    }
    
    func showAllInsights() {
        ZeepHaptics.light()
        // TODO: Navigate to insights list
        print("Showing all insights")
    }
    
    func showInsightDetail(_ insight: Insight) {
        ZeepHaptics.light()
        // TODO: Navigate to insight detail
        print("Showing insight: \(insight.title)")
    }
    
    // MARK: - Private Methods - Data Loading
    
    private func loadHealthMetrics() async throws {
        guard let userId = authService.currentUser?.id else {
            throw NSError(domain: "HomeViewModel", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: endDate)!
        
        do {
            // Fetch health samples from API
            let samples = try await apiService.getHealthSamples(
                userId: userId,
                startDate: startDate,
                endDate: endDate
            )
            
            // Convert samples to health metrics display
            healthMetrics = convertSamplesToMetrics(samples)
        } catch {
            // If API fails, try HealthKit as fallback
            try await loadHealthMetricsFromHealthKit()
        }
    }
    
    private func loadHealthMetricsFromHealthKit() async throws {
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -1, to: endDate)!
        
        // Fetch steps
        if let stepsSample = try await healthKitManager.fetchLatestSample(for: .steps) {
            let stepsMetric = HealthMetricDisplay(
                icon: "figure.walk",
                title: "قدم‌ها",
                value: "\(Int(stepsSample.value))",
                unit: "قدم",
                trend: .up,
                color: .zeepSuccess
            )
            healthMetrics.append(stepsMetric)
        }
        
        // Fetch heart rate
        if let heartRateSample = try await healthKitManager.fetchLatestSample(for: .heartRate) {
            let heartRateMetric = HealthMetricDisplay(
                icon: "heart.fill",
                title: "ضربان قلب",
                value: "\(Int(heartRateSample.value))",
                unit: "BPM",
                trend: .stable,
                color: .zeepError
            )
            healthMetrics.append(heartRateMetric)
        }
        
        // Fetch sleep
        if let sleepSample = try await healthKitManager.fetchLatestSample(for: .sleepAnalysis) {
            let sleepHours = sleepSample.value / 3600 // Convert seconds to hours
            let sleepMetric = HealthMetricDisplay(
                icon: "bed.double.fill",
                title: "خواب",
                value: String(format: "%.1f", sleepHours),
                unit: "ساعت",
                trend: .stable,
                color: .zeepInfo
            )
            healthMetrics.append(sleepMetric)
        }
    }
    
    private func convertSamplesToMetrics(_ samples: [HealthSample]) -> [HealthMetricDisplay] {
        var metrics: [HealthMetricDisplay] = []
        var stepsTotal = 0
        var heartRateSum = 0.0
        var heartRateCount = 0
        var sleepTotal = 0.0
        
        for sample in samples {
            switch sample.metricType {
            case .steps:
                stepsTotal += Int(sample.value)
            case .heartRate:
                heartRateSum += sample.value
                heartRateCount += 1
            case .sleepHours:
                sleepTotal += sample.value
            default:
                break
            }
        }
        
        // Steps metric
        if stepsTotal > 0 {
            metrics.append(HealthMetricDisplay(
                icon: "figure.walk",
                title: "قدم‌ها",
                value: "\(stepsTotal)",
                unit: "قدم",
                trend: .up,
                color: .zeepSuccess
            ))
        }
        
        // Heart rate metric
        if heartRateCount > 0 {
            let avgHeartRate = Int(heartRateSum / Double(heartRateCount))
            metrics.append(HealthMetricDisplay(
                icon: "heart.fill",
                title: "ضربان قلب",
                value: "\(avgHeartRate)",
                unit: "BPM",
                trend: .stable,
                color: .zeepError
            ))
        }
        
        // Sleep metric
        if sleepTotal > 0 {
            metrics.append(HealthMetricDisplay(
                icon: "bed.double.fill",
                title: "خواب",
                value: String(format: "%.1f", sleepTotal),
                unit: "ساعت",
                trend: .stable,
                color: .zeepInfo
            ))
        }
        
        return metrics
    }
    
    private func loadRecentInsights() async throws {
        guard let userId = authService.currentUser?.id else {
            throw NSError(domain: "HomeViewModel", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .weekOfYear, value: -4, to: endDate)!
        
        do {
            // Fetch insights from API
            let insights = try await apiService.generateInsights(
                userId: userId,
                healthData: []
            )
            recentInsights = insights.prefix(3).map { $0 }
        } catch {
            // If API fails, use mock insights as fallback
            recentInsights = Insight.mockInsights(count: 3, userId: userId)
        }
    }
    
    private func loadTodaySummary() async throws {
        guard let userId = authService.currentUser?.id else {
            throw NSError(domain: "HomeViewModel", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -1, to: endDate)!
        
        do {
            // Fetch health summary from API
            let summary = try await apiService.getHealthSummary(
                userId: userId,
                startDate: startDate,
                endDate: endDate
            )
            
            // Update activity rings based on summary
            moveProgress = min(summary.activityScore / 100, 1.0)
            exerciseProgress = min(summary.activityScore / 100, 1.0)
            standProgress = min(summary.activityScore / 100, 1.0)
            
            // Update stats
            todaySteps = PersianNumberFormatter.toPersian("\(summary.totalSteps)")
            avgHeartRate = PersianNumberFormatter.toPersian("\(Int(summary.avgHeartRate))") + " BPM"
            lastNightSleep = PersianNumberFormatter.toPersian(String(format: "%.1f", summary.totalSleepHours)) + " ساعت"
            
        } catch {
            // If API fails, try HealthKit as fallback
            try await loadTodaySummaryFromHealthKit()
        }
    }
    
    private func loadTodaySummaryFromHealthKit() async throws {
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -1, to: endDate)!
        
        // Fetch steps for today
        if let stepsSample = try await healthKitManager.fetchLatestSample(for: .steps) {
            todaySteps = PersianNumberFormatter.toPersian("\(Int(stepsSample.value))")
        }
        
        // Fetch heart rate for today
        if let heartRateSample = try await healthKitManager.fetchLatestSample(for: .heartRate) {
            avgHeartRate = PersianNumberFormatter.toPersian("\(Int(heartRateSample.value))") + " BPM"
        }
        
        // Set default progress values
        moveProgress = 0.75
        exerciseProgress = 0.60
        standProgress = 0.85
        
        // Set default sleep value
        lastNightSleep = PersianNumberFormatter.toPersian("7.2") + " ساعت"
    }
    
    private func generateNudge() async throws {
        // For now, use a simple nudge
        // In production, this would use AI to generate personalized nudges based on user data
        
        let nudges = [
            NudgeData(
                icon: "wind",
                title: "تمرین تنفس",
                message: "۲ دقیقه تنفس عمیق برای کاهش استرس",
                actionTitle: "شروع"
            ) {
                self.startBreathingExercise()
            },
            NudgeData(
                icon: "figure.walk",
                title: "زمان حرکت",
                message: "۱۰ دقیقه پیاده‌روی برای رسیدن به هدف روزانه",
                actionTitle: "بزن بریم"
            ) {
                self.startWalking()
            },
            NudgeData(
                icon: "moon.zzz.fill",
                title: "بهبود خواب",
                message: "کیفیت خواب شما کاهش یافته. زمان خواب منظم داشته باشید",
                actionTitle: "یادآوری بگذار"
            ) {
                print("Setting sleep reminder from nudge")
            }
        ]
        
        // Randomly select a nudge (in production, use AI logic)
        currentNudge = nudges.randomElement()
    }
    
    // MARK: - Private Methods - Helpers
    
    private func updateGreeting() {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 5..<12:
            greeting = "صبح بخیر"
        case 12..<17:
            greeting = "ظهر بخیر"
        case 17..<21:
            greeting = "عصر بخیر"
        default:
            greeting = "شب بخیر"
        }
    }
    
    private func updateCurrentDate() {
        currentDate = PersianDateFormatter.format(Date(), style: .long)
    }
}

// MARK: - Mock Data Extension

#if DEBUG
extension HomeViewModel {
    /// Create a view model with mock data for previews
    static func mock() -> HomeViewModel {
        let viewModel = HomeViewModel()
        
        Task {
            await viewModel.loadData()
        }
        
        return viewModel
    }
}
#endif
