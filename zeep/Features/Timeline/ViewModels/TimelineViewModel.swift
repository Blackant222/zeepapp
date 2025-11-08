//
//  TimelineViewModel.swift
//  zeep
//
//  Timeline View Model
//  Manages chart data and statistics
//

import Foundation
import SwiftUI

// MARK: - Timeline View Model

@MainActor
class TimelineViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var chartData: [ChartDataPoint] = []
    @Published var currentValue: String = "--"
    @Published var trend: TrendDirection?
    @Published var avgValue: String = "--"
    @Published var minValue: String = "--"
    @Published var maxValue: String = "--"
    @Published var correlations: [CorrelationData] = []
    @Published var availableMetrics: [HealthMetricType] = []
    @Published var isLoading = false
    
    // MARK: - Dependencies
    
    private let healthKitManager = HealthKitManager.shared
    private let apiService = APIService.shared
    private let authService = AuthService.shared
    
    // MARK: - Initialization
    
    init() {
        setupAvailableMetrics()
    }
    
    // MARK: - Public Methods
    
    func loadData(period: TimePeriod, metric: HealthMetricType) async {
        isLoading = true
        defer { isLoading = false }
        
        guard let userId = authService.currentUser?.id else {
            // Use mock data if not authenticated
            chartData = generateMockChartData(period: period, metric: metric)
            calculateStatistics(metric: metric)
            correlations = generateMockCorrelations(metric: metric)
            return
        }
        
        let endDate = Date()
        let startDate = getDateForPeriod(period, endDate: endDate)
        
        do {
            // Fetch real data from API
            let samples = try await apiService.getHealthSamples(
                userId: userId,
                startDate: startDate,
                endDate: endDate
            )
            
            // Convert samples to chart data
            chartData = convertSamplesToChartData(samples, period: period)
            
            // Calculate statistics
            calculateStatistics(metric: metric)
            
            // Fetch correlations from API
            correlations = try await apiService.getCorrelations(
                userId: userId,
                metric: metric,
                startDate: startDate,
                endDate: endDate
            )
            
        } catch {
            // If API fails, use HealthKit as fallback
            try await loadDataFromHealthKit(period: period, metric: metric)
        }
    }
    
    private func loadDataFromHealthKit(period: TimePeriod, metric: HealthMetricType) async throws {
        let endDate = Date()
        let startDate = getDateForPeriod(period, endDate: endDate)
        
        // Fetch data from HealthKit
        let samples = try await healthKitManager.fetchSamples(
            for: metric,
            startDate: startDate,
            endDate: endDate
        )
        
        // Convert samples to chart data
        chartData = convertHealthKitSamplesToChartData(samples, period: period)
        
        // Calculate statistics
        calculateStatistics(metric: metric)
        
        // Generate mock correlations as fallback
        correlations = generateMockCorrelations(metric: metric)
    }
    
    private func getDateForPeriod(_ period: TimePeriod, endDate: Date) -> Date {
        switch period {
        case .day:
            return Calendar.current.date(byAdding: .day, value: -1, to: endDate)!
        case .week:
            return Calendar.current.date(byAdding: .weekOfYear, value: -1, to: endDate)!
        case .month:
            return Calendar.current.date(byAdding: .month, value: -1, to: endDate)!
        case .year:
            return Calendar.current.date(byAdding: .year, value: -1, to: endDate)!
        }
    }
    
    private func convertSamplesToChartData(_ samples: [HealthSample], period: TimePeriod) -> [ChartDataPoint] {
        var chartData: [ChartDataPoint] = []
        
        // Group samples by time period
        let groupedSamples = groupSamplesByPeriod(samples, period: period)
        
        for (date, value) in groupedSamples {
            chartData.append(ChartDataPoint(date: date, value: value))
        }
        
        // Sort by date
        chartData.sort { $0.date < $1.date }
        
        return chartData
    }
    
    private func convertHealthKitSamplesToChartData(_ samples: [HealthSample], period: TimePeriod) -> [ChartDataPoint] {
        var chartData: [ChartDataPoint] = []
        
        // Group samples by time period
        let groupedSamples = groupSamplesByPeriod(samples, period: period)
        
        for (date, value) in groupedSamples {
            chartData.append(ChartDataPoint(date: date, value: value))
        }
        
        // Sort by date
        chartData.sort { $0.date < $1.date }
        
        return chartData
    }
    
    private func groupSamplesByPeriod(_ samples: [HealthSample], period: TimePeriod) -> [Date: Double] {
        var groupedData: [Date: Double] = [:]
        
        for sample in samples {
            let keyDate = getDateKeyForPeriod(sample.date, period: period)
            
            if let existingValue = groupedData[keyDate] {
                // Average the values
                groupedData[keyDate] = (existingValue + sample.value) / 2
            } else {
                groupedData[keyDate] = sample.value
            }
        }
        
        return groupedData
    }
    
    private func getDateKeyForPeriod(_ date: Date, period: TimePeriod) -> Date {
        let calendar = Calendar.current
        
        switch period {
        case .day:
            // Return the start of the hour
            return calendar.date(from: calendar.dateComponents([.year, .month, .day, .hour], from: date))!
        case .week:
            // Return the start of the day
            return calendar.date(from: calendar.dateComponents([.year, .month, .day], from: date))!
        case .month:
            // Return the start of the day
            return calendar.date(from: calendar.dateComponents([.year, .month, .day], from: date))!
        case .year:
            // Return the start of the month
            return calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        }
    }
    
    func refresh(period: TimePeriod, metric: HealthMetricType) async {
        await loadData(period: period, metric: metric)
    }
    
    // MARK: - Private Methods
    
    private func setupAvailableMetrics() {
        availableMetrics = [
            .heartRate,
            .heartRateVariability,
            .steps,
            .sleepAnalysis,
            .activeEnergyBurned,
            .restingHeartRate
        ]
    }
    
    private func generateMockChartData(period: TimePeriod, metric: HealthMetricType) -> [ChartDataPoint] {
        let now = Date()
        let dataPoints: Int
        let interval: TimeInterval
        
        switch period {
        case .day:
            dataPoints = 24
            interval = 3600 // 1 hour
        case .week:
            dataPoints = 7
            interval = 86400 // 1 day
        case .month:
            dataPoints = 30
            interval = 86400 // 1 day
        case .year:
            dataPoints = 12
            interval = 86400 * 30 // ~1 month
        }
        
        let baseValue = getBaseValue(for: metric)
        let variance = getVariance(for: metric)
        
        return (0..<dataPoints).map { i in
            let date = now.addingTimeInterval(-Double(dataPoints - i) * interval)
            let randomVariance = Double.random(in: -variance...variance)
            let value = baseValue + randomVariance
            return ChartDataPoint(date: date, value: max(0, value))
        }
    }
    
    private func calculateStatistics(metric: HealthMetricType) {
        guard !chartData.isEmpty else {
            currentValue = "--"
            avgValue = "--"
            minValue = "--"
            maxValue = "--"
            trend = nil
            return
        }
        
        let values = chartData.map { $0.value }
        let avg = values.reduce(0, +) / Double(values.count)
        let min = values.min() ?? 0
        let max = values.max() ?? 0
        let current = values.last ?? 0
        
        // Format values
        currentValue = metric.formatValue(current)
        avgValue = metric.formatValue(avg)
        minValue = metric.formatValue(min)
        maxValue = metric.formatValue(max)
        
        // Calculate trend
        if chartData.count >= 2 {
            let recent = Array(chartData.suffix(3)).map { $0.value }
            let earlier = Array(chartData.prefix(3)).map { $0.value }
            let recentAvg = recent.reduce(0, +) / Double(recent.count)
            let earlierAvg = earlier.reduce(0, +) / Double(earlier.count)
            
            let change = (recentAvg - earlierAvg) / earlierAvg
            
            if change > 0.05 {
                trend = .up
            } else if change < -0.05 {
                trend = .down
            } else {
                trend = .stable
            }
        }
    }
    
    private func generateMockCorrelations(metric: HealthMetricType) -> [CorrelationData] {
        switch metric {
        case .heartRate:
            return [
                CorrelationData(
                    title: "ضربان قلب و استرس",
                    description: "افزایش ضربان قلب با سطح استرس بالاتر همبستگی دارد",
                    strength: "قوی"
                ),
                CorrelationData(
                    title: "ضربان قلب و خواب",
                    description: "خواب کمتر با ضربان قلب بالاتر مرتبط است",
                    strength: "متوسط"
                )
            ]
        case .sleepAnalysis:
            return [
                CorrelationData(
                    title: "خواب و HRV",
                    description: "خواب بهتر با HRV بالاتر همبستگی دارد",
                    strength: "قوی"
                )
            ]
        default:
            return []
        }
    }
    
    private func getBaseValue(for metric: HealthMetricType) -> Double {
        switch metric {
        case .heartRate: return 72
        case .heartRateVariability: return 45
        case .steps: return 8000
        case .sleepAnalysis: return 7.5
        case .activeEnergyBurned: return 400
        case .restingHeartRate: return 65
        default: return 50
        }
    }
    
    private func getVariance(for metric: HealthMetricType) -> Double {
        switch metric {
        case .heartRate: return 10
        case .heartRateVariability: return 8
        case .steps: return 2000
        case .sleepAnalysis: return 1.5
        case .activeEnergyBurned: return 100
        case .restingHeartRate: return 5
        default: return 10
        }
    }
}
