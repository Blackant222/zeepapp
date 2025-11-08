//
//  DerivedFeature.swift
//  zeep
//
//  SwiftData Model for Derived/Computed Health Features
//  Stores calculated metrics and aggregations
//

import Foundation
import SwiftData

// MARK: - Derived Feature Model

@Model
final class DerivedFeature {
    // MARK: - Properties
    
    /// Unique identifier
    var id: UUID
    
    /// User identifier
    var userId: String
    
    /// Feature name/type
    var featureName: String
    
    /// Time window start
    var windowStart: Date
    
    /// Time window end
    var windowEnd: Date
    
    /// Computed value
    var value: Double
    
    /// Unit of measurement
    var unit: String
    
    /// Computation method/version
    var methodVersion: String
    
    /// Source metric types used (JSON array)
    var sourceMetrics: String
    
    /// Metadata (JSON)
    var metadata: String?
    
    /// Confidence score (0.0 to 1.0)
    var confidence: Double
    
    /// Creation timestamp
    var computedAt: Date
    
    // MARK: - Computed Properties
    
    /// Feature type enum
    var featureTypeEnum: DerivedFeatureType? {
        return DerivedFeatureType(rawValue: featureName)
    }
    
    /// Window duration in seconds
    var windowDuration: TimeInterval {
        return windowEnd.timeIntervalSince(windowStart)
    }
    
    /// Parsed source metrics
    var parsedSourceMetrics: [HealthMetricType] {
        guard let data = sourceMetrics.data(using: .utf8),
              let metrics = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return metrics.compactMap { HealthMetricType(rawValue: $0) }
    }
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        userId: String,
        featureName: DerivedFeatureType,
        windowStart: Date,
        windowEnd: Date,
        value: Double,
        unit: String,
        methodVersion: String = "1.0",
        sourceMetrics: [HealthMetricType] = [],
        metadata: String? = nil,
        confidence: Double = 1.0
    ) {
        self.id = id
        self.userId = userId
        self.featureName = featureName.rawValue
        self.windowStart = windowStart
        self.windowEnd = windowEnd
        self.value = value
        self.unit = unit
        self.methodVersion = methodVersion
        self.metadata = metadata
        self.confidence = confidence
        self.computedAt = Date()
        
        // Encode source metrics to JSON
        if let metricsData = try? JSONEncoder().encode(sourceMetrics.map { $0.rawValue }),
           let metricsString = String(data: metricsData, encoding: .utf8) {
            self.sourceMetrics = metricsString
        } else {
            self.sourceMetrics = "[]"
        }
    }
    
    // MARK: - Helper Methods
    
    /// Get formatted value for display
    func formattedValue(usePersianNumerals: Bool = true) -> String {
        let formatted = String(format: "%.1f", value)
        return usePersianNumerals ? PersianNumberFormatter.toPersian(formatted) : formatted
    }
}

// MARK: - Derived Feature Type Enum

enum DerivedFeatureType: String, Codable, CaseIterable {
    // Stress & Recovery
    case stressIndex = "stress_index"
    case recoveryScore = "recovery_score"
    case fatigueLevel = "fatigue_level"
    case readinessScore = "readiness_score"
    
    // Sleep
    case sleepQualityIndex = "sleep_quality_index"
    case sleepDebt = "sleep_debt"
    case sleepEfficiency = "sleep_efficiency"
    case sleepConsistency = "sleep_consistency"
    
    // Heart Health
    case restingHeartRateBaseline = "resting_hr_baseline"
    case hrvBaseline = "hrv_baseline"
    case heartRateReserve = "heart_rate_reserve"
    case cardiovascularStrain = "cardiovascular_strain"
    
    // Activity
    case activityLevel = "activity_level"
    case sedentaryTime = "sedentary_time"
    case activeMinutes = "active_minutes"
    case trainingLoad = "training_load"
    case weeklyActivityTrend = "weekly_activity_trend"
    
    // Cycle (Women)
    case cyclePhase = "cycle_phase"
    case cycleDayEstimate = "cycle_day_estimate"
    case ovulationProbability = "ovulation_probability"
    case symptomSeverity = "symptom_severity"
    
    // Trends & Patterns
    case weeklyHRTrend = "weekly_hr_trend"
    case weeklyHRVTrend = "weekly_hrv_trend"
    case weeklyStepsTrend = "weekly_steps_trend"
    case weeklySleepTrend = "weekly_sleep_trend"
    
    // Anomalies
    case anomalyScore = "anomaly_score"
    case deviationFromBaseline = "deviation_from_baseline"
    
    var displayName: String {
        switch self {
        case .stressIndex: return "Stress Index"
        case .recoveryScore: return "Recovery Score"
        case .fatigueLevel: return "Fatigue Level"
        case .readinessScore: return "Readiness Score"
        case .sleepQualityIndex: return "Sleep Quality Index"
        case .sleepDebt: return "Sleep Debt"
        case .sleepEfficiency: return "Sleep Efficiency"
        case .sleepConsistency: return "Sleep Consistency"
        case .restingHeartRateBaseline: return "Resting HR Baseline"
        case .hrvBaseline: return "HRV Baseline"
        case .heartRateReserve: return "Heart Rate Reserve"
        case .cardiovascularStrain: return "Cardiovascular Strain"
        case .activityLevel: return "Activity Level"
        case .sedentaryTime: return "Sedentary Time"
        case .activeMinutes: return "Active Minutes"
        case .trainingLoad: return "Training Load"
        case .weeklyActivityTrend: return "Weekly Activity Trend"
        case .cyclePhase: return "Cycle Phase"
        case .cycleDayEstimate: return "Cycle Day"
        case .ovulationProbability: return "Ovulation Probability"
        case .symptomSeverity: return "Symptom Severity"
        case .weeklyHRTrend: return "Weekly HR Trend"
        case .weeklyHRVTrend: return "Weekly HRV Trend"
        case .weeklyStepsTrend: return "Weekly Steps Trend"
        case .weeklySleepTrend: return "Weekly Sleep Trend"
        case .anomalyScore: return "Anomaly Score"
        case .deviationFromBaseline: return "Deviation from Baseline"
        }
    }
    
    var persianName: String {
        switch self {
        case .stressIndex: return "شاخص استرس"
        case .recoveryScore: return "امتیاز بازیابی"
        case .fatigueLevel: return "سطح خستگی"
        case .readinessScore: return "آمادگی"
        case .sleepQualityIndex: return "شاخص کیفیت خواب"
        case .sleepDebt: return "بدهی خواب"
        case .sleepEfficiency: return "کارایی خواب"
        case .sleepConsistency: return "ثبات خواب"
        case .restingHeartRateBaseline: return "ضربان قلب پایه"
        case .hrvBaseline: return "HRV پایه"
        case .heartRateReserve: return "ذخیره ضربان قلب"
        case .cardiovascularStrain: return "فشار قلبی‌عروقی"
        case .activityLevel: return "سطح فعالیت"
        case .sedentaryTime: return "زمان بی‌تحرکی"
        case .activeMinutes: return "دقایق فعال"
        case .trainingLoad: return "بار تمرینی"
        case .weeklyActivityTrend: return "روند فعالیت هفتگی"
        case .cyclePhase: return "فاز چرخه"
        case .cycleDayEstimate: return "روز چرخه"
        case .ovulationProbability: return "احتمال تخمک‌گذاری"
        case .symptomSeverity: return "شدت علائم"
        case .weeklyHRTrend: return "روند ضربان قلب هفتگی"
        case .weeklyHRVTrend: return "روند HRV هفتگی"
        case .weeklyStepsTrend: return "روند قدم‌ها هفتگی"
        case .weeklySleepTrend: return "روند خواب هفتگی"
        case .anomalyScore: return "امتیاز ناهنجاری"
        case .deviationFromBaseline: return "انحراف از پایه"
        }
    }
    
    var category: FeatureCategory {
        switch self {
        case .stressIndex, .recoveryScore, .fatigueLevel, .readinessScore:
            return .stressRecovery
        case .sleepQualityIndex, .sleepDebt, .sleepEfficiency, .sleepConsistency:
            return .sleep
        case .restingHeartRateBaseline, .hrvBaseline, .heartRateReserve, .cardiovascularStrain:
            return .heart
        case .activityLevel, .sedentaryTime, .activeMinutes, .trainingLoad, .weeklyActivityTrend:
            return .activity
        case .cyclePhase, .cycleDayEstimate, .ovulationProbability, .symptomSeverity:
            return .cycle
        case .weeklyHRTrend, .weeklyHRVTrend, .weeklyStepsTrend, .weeklySleepTrend:
            return .trends
        case .anomalyScore, .deviationFromBaseline:
            return .anomalies
        }
    }
    
    enum FeatureCategory: String, Codable {
        case stressRecovery = "stress_recovery"
        case sleep = "sleep"
        case heart = "heart"
        case activity = "activity"
        case cycle = "cycle"
        case trends = "trends"
        case anomalies = "anomalies"
        
        var displayName: String {
            switch self {
            case .stressRecovery: return "Stress & Recovery"
            case .sleep: return "Sleep"
            case .heart: return "Heart"
            case .activity: return "Activity"
            case .cycle: return "Cycle"
            case .trends: return "Trends"
            case .anomalies: return "Anomalies"
            }
        }
        
        var persianName: String {
            switch self {
            case .stressRecovery: return "استرس و بازیابی"
            case .sleep: return "خواب"
            case .heart: return "قلب"
            case .activity: return "فعالیت"
            case .cycle: return "چرخه"
            case .trends: return "روندها"
            case .anomalies: return "ناهنجاری‌ها"
            }
        }
    }
}

// MARK: - Mock Data

#if DEBUG
extension DerivedFeature {
    /// Create a mock derived feature for testing
    static func mock(
        featureType: DerivedFeatureType = .stressIndex,
        value: Double = 65.0,
        userId: String = "test_user"
    ) -> DerivedFeature {
        let now = Date()
        let windowStart = now.addingTimeInterval(-3600 * 24) // 24 hours ago
        
        return DerivedFeature(
            userId: userId,
            featureName: featureType,
            windowStart: windowStart,
            windowEnd: now,
            value: value,
            unit: featureType == .stressIndex ? "index" : "score",
            sourceMetrics: [.heartRate, .heartRateVariability],
            confidence: 0.85
        )
    }
    
    /// Create multiple mock features
    static func mockFeatures(userId: String = "test_user") -> [DerivedFeature] {
        return [
            mock(featureType: .stressIndex, value: 65.0, userId: userId),
            mock(featureType: .sleepQualityIndex, value: 78.0, userId: userId),
            mock(featureType: .recoveryScore, value: 72.0, userId: userId),
            mock(featureType: .activityLevel, value: 85.0, userId: userId)
        ]
    }
}
#endif
