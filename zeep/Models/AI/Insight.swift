//
//  Insight.swift
//  zeep
//
//  SwiftData Model for AI-Generated Insights
//  Stores personalized health insights and recommendations
//

import Foundation
import SwiftData

// MARK: - Insight Model

@Model
final class Insight {
    // MARK: - Properties
    
    /// Unique identifier
    var id: UUID
    
    /// User identifier
    var userId: String
    
    /// Timestamp when insight was generated
    var timestamp: Date
    
    /// Type of insight
    var insightType: String
    
    /// Confidence score (0.0 to 1.0)
    var confidence: Double
    
    /// Title of the insight
    var title: String
    
    /// Detailed explanation
    var explanation: String
    
    /// Severity level
    var severity: String
    
    /// Category
    var category: String
    
    /// Related metric types (JSON array)
    var relatedMetrics: String
    
    /// Feature references (JSON array of feature IDs)
    var featureRefs: String
    
    /// Model version that generated this insight
    var modelVersion: String
    
    /// Whether user has acknowledged this insight
    var acknowledged: Bool
    
    /// Whether user dismissed this insight
    var dismissed: Bool
    
    /// User feedback on insight accuracy (1-5 stars, optional)
    var userRating: Int?
    
    /// Action plan ID if one was created from this insight
    var actionPlanId: String?
    
    /// Creation timestamp
    var createdAt: Date
    
    /// Expiry date (insights can expire after certain time)
    var expiresAt: Date?
    
    // MARK: - Computed Properties
    
    /// Insight type enum
    var insightTypeEnum: InsightType? {
        return InsightType(rawValue: insightType)
    }
    
    /// Severity enum
    var severityEnum: InsightSeverity {
        return InsightSeverity(rawValue: severity) ?? .info
    }
    
    /// Category enum
    var categoryEnum: InsightCategory {
        return InsightCategory(rawValue: category) ?? .general
    }
    
    /// Parsed related metrics
    var parsedRelatedMetrics: [HealthMetricType] {
        guard let data = relatedMetrics.data(using: .utf8),
              let metrics = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return metrics.compactMap { HealthMetricType(rawValue: $0) }
    }
    
    /// Check if insight is still valid
    var isValid: Bool {
        guard let expiresAt = expiresAt else { return true }
        return Date() < expiresAt
    }
    
    /// Check if insight is high priority
    var isHighPriority: Bool {
        return severityEnum == .warning || severityEnum == .critical
    }
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        userId: String,
        timestamp: Date = Date(),
        insightType: InsightType,
        confidence: Double,
        title: String,
        explanation: String,
        severity: InsightSeverity = .info,
        category: InsightCategory = .general,
        relatedMetrics: [HealthMetricType] = [],
        featureRefs: [String] = [],
        modelVersion: String = "1.0",
        expiresAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.timestamp = timestamp
        self.insightType = insightType.rawValue
        self.confidence = confidence
        self.title = title
        self.explanation = explanation
        self.severity = severity.rawValue
        self.category = category.rawValue
        self.modelVersion = modelVersion
        self.acknowledged = false
        self.dismissed = false
        self.createdAt = Date()
        self.expiresAt = expiresAt
        
        // Encode arrays to JSON
        if let metricsData = try? JSONEncoder().encode(relatedMetrics.map { $0.rawValue }),
           let metricsString = String(data: metricsData, encoding: .utf8) {
            self.relatedMetrics = metricsString
        } else {
            self.relatedMetrics = "[]"
        }
        
        if let refsData = try? JSONEncoder().encode(featureRefs),
           let refsString = String(data: refsData, encoding: .utf8) {
            self.featureRefs = refsString
        } else {
            self.featureRefs = "[]"
        }
    }
    
    // MARK: - Helper Methods
    
    /// Mark insight as acknowledged
    func acknowledge() {
        acknowledged = true
    }
    
    /// Dismiss insight
    func dismiss() {
        dismissed = true
    }
    
    /// Rate insight
    func rate(_ rating: Int) {
        userRating = max(1, min(5, rating))
    }
    
    /// Link to action plan
    func linkToActionPlan(_ planId: String) {
        actionPlanId = planId
    }
}

// MARK: - Insight Type Enum

enum InsightType: String, Codable, CaseIterable {
    // Stress & Recovery
    case stressDetected = "stress_detected"
    case recoveryNeeded = "recovery_needed"
    case overtraining = "overtraining"
    case goodRecovery = "good_recovery"
    
    // Sleep
    case poorSleep = "poor_sleep"
    case sleepDebt = "sleep_debt"
    case goodSleep = "good_sleep"
    case sleepPatternChange = "sleep_pattern_change"
    
    // Activity
    case inactivityWarning = "inactivity_warning"
    case activityGoalMet = "activity_goal_met"
    case unusualActivity = "unusual_activity"
    
    // Heart Health
    case elevatedHeartRate = "elevated_heart_rate"
    case lowHRV = "low_hrv"
    case heartRateAnomaly = "heart_rate_anomaly"
    case goodHeartHealth = "good_heart_health"
    
    // Cycle (Women)
    case cyclePhaseChange = "cycle_phase_change"
    case ovulationPredicted = "ovulation_predicted"
    case periodPredicted = "period_predicted"
    case cycleIrregularity = "cycle_irregularity"
    
    // General
    case positiveProgress = "positive_progress"
    case goalAchieved = "goal_achieved"
    case trendImprovement = "trend_improvement"
    case trendDeclining = "trend_declining"
    case anomalyDetected = "anomaly_detected"
    
    var displayName: String {
        switch self {
        case .stressDetected: return "Stress Detected"
        case .recoveryNeeded: return "Recovery Needed"
        case .overtraining: return "Overtraining Risk"
        case .goodRecovery: return "Good Recovery"
        case .poorSleep: return "Poor Sleep Quality"
        case .sleepDebt: return "Sleep Debt"
        case .goodSleep: return "Good Sleep"
        case .sleepPatternChange: return "Sleep Pattern Changed"
        case .inactivityWarning: return "Low Activity"
        case .activityGoalMet: return "Activity Goal Met"
        case .unusualActivity: return "Unusual Activity"
        case .elevatedHeartRate: return "Elevated Heart Rate"
        case .lowHRV: return "Low HRV"
        case .heartRateAnomaly: return "Heart Rate Anomaly"
        case .goodHeartHealth: return "Good Heart Health"
        case .cyclePhaseChange: return "Cycle Phase Change"
        case .ovulationPredicted: return "Ovulation Predicted"
        case .periodPredicted: return "Period Predicted"
        case .cycleIrregularity: return "Cycle Irregularity"
        case .positiveProgress: return "Positive Progress"
        case .goalAchieved: return "Goal Achieved"
        case .trendImprovement: return "Improving Trend"
        case .trendDeclining: return "Declining Trend"
        case .anomalyDetected: return "Anomaly Detected"
        }
    }
    
    var persianName: String {
        switch self {
        case .stressDetected: return "استرس شناسایی شد"
        case .recoveryNeeded: return "نیاز به استراحت"
        case .overtraining: return "خطر تمرین بیش از حد"
        case .goodRecovery: return "بازیابی خوب"
        case .poorSleep: return "کیفیت خواب ضعیف"
        case .sleepDebt: return "کمبود خواب"
        case .goodSleep: return "خواب خوب"
        case .sleepPatternChange: return "تغییر الگوی خواب"
        case .inactivityWarning: return "فعالیت کم"
        case .activityGoalMet: return "هدف فعالیت محقق شد"
        case .unusualActivity: return "فعالیت غیرعادی"
        case .elevatedHeartRate: return "ضربان قلب بالا"
        case .lowHRV: return "HRV پایین"
        case .heartRateAnomaly: return "ناهنجاری ضربان قلب"
        case .goodHeartHealth: return "سلامت قلب خوب"
        case .cyclePhaseChange: return "تغییر فاز چرخه"
        case .ovulationPredicted: return "پیش‌بینی تخمک‌گذاری"
        case .periodPredicted: return "پیش‌بینی پریود"
        case .cycleIrregularity: return "بی‌نظمی چرخه"
        case .positiveProgress: return "پیشرفت مثبت"
        case .goalAchieved: return "هدف محقق شد"
        case .trendImprovement: return "روند بهبود"
        case .trendDeclining: return "روند نزولی"
        case .anomalyDetected: return "ناهنجاری شناسایی شد"
        }
    }
    
    var icon: String {
        switch self {
        case .stressDetected, .recoveryNeeded, .overtraining:
            return "exclamationmark.triangle.fill"
        case .goodRecovery:
            return "checkmark.circle.fill"
        case .poorSleep, .sleepDebt:
            return "moon.zzz.fill"
        case .goodSleep:
            return "moon.stars.fill"
        case .sleepPatternChange:
            return "moon.circle.fill"
        case .inactivityWarning:
            return "figure.walk.circle"
        case .activityGoalMet:
            return "trophy.fill"
        case .unusualActivity:
            return "bolt.circle.fill"
        case .elevatedHeartRate, .heartRateAnomaly:
            return "heart.fill"
        case .lowHRV:
            return "waveform.path.ecg"
        case .goodHeartHealth:
            return "heart.circle.fill"
        case .cyclePhaseChange, .ovulationPredicted, .periodPredicted:
            return "calendar.circle.fill"
        case .cycleIrregularity:
            return "exclamationmark.circle.fill"
        case .positiveProgress, .goalAchieved, .trendImprovement:
            return "arrow.up.circle.fill"
        case .trendDeclining:
            return "arrow.down.circle.fill"
        case .anomalyDetected:
            return "exclamationmark.triangle.fill"
        }
    }
}

// MARK: - Insight Severity Enum

enum InsightSeverity: String, Codable, CaseIterable {
    case info = "info"
    case success = "success"
    case warning = "warning"
    case critical = "critical"
    
    var displayName: String {
        switch self {
        case .info: return "Info"
        case .success: return "Success"
        case .warning: return "Warning"
        case .critical: return "Critical"
        }
    }
    
    var persianName: String {
        switch self {
        case .info: return "اطلاعات"
        case .success: return "موفقیت"
        case .warning: return "هشدار"
        case .critical: return "بحرانی"
        }
    }
    
    var color: String {
        switch self {
        case .info: return "zeepInfo"
        case .success: return "zeepSuccess"
        case .warning: return "zeepWarning"
        case .critical: return "zeepError"
        }
    }
}

// MARK: - Insight Category Enum

enum InsightCategory: String, Codable, CaseIterable {
    case general = "general"
    case heart = "heart"
    case activity = "activity"
    case sleep = "sleep"
    case stress = "stress"
    case recovery = "recovery"
    case cycle = "cycle"
    case nutrition = "nutrition"
    
    var displayName: String {
        switch self {
        case .general: return "General"
        case .heart: return "Heart Health"
        case .activity: return "Activity"
        case .sleep: return "Sleep"
        case .stress: return "Stress"
        case .recovery: return "Recovery"
        case .cycle: return "Cycle"
        case .nutrition: return "Nutrition"
        }
    }
    
    var persianName: String {
        switch self {
        case .general: return "عمومی"
        case .heart: return "سلامت قلب"
        case .activity: return "فعالیت"
        case .sleep: return "خواب"
        case .stress: return "استرس"
        case .recovery: return "بازیابی"
        case .cycle: return "چرخه"
        case .nutrition: return "تغذیه"
        }
    }
}

// MARK: - Mock Data

#if DEBUG
extension Insight {
    /// Create a mock insight for testing
    static func mock(
        insightType: InsightType = .stressDetected,
        severity: InsightSeverity = .warning,
        userId: String = "test_user"
    ) -> Insight {
        return Insight(
            userId: userId,
            insightType: insightType,
            confidence: 0.85,
            title: insightType.persianName,
            explanation: "این یک توضیح نمونه برای بینش است. داده‌های شما نشان می‌دهد که...",
            severity: severity,
            category: .stress,
            relatedMetrics: [.heartRate, .heartRateVariability],
            modelVersion: "1.0"
        )
    }
    
    /// Create multiple mock insights
    static func mockInsights(count: Int = 5, userId: String = "test_user") -> [Insight] {
        let types: [InsightType] = [.stressDetected, .poorSleep, .goodRecovery, .activityGoalMet, .lowHRV]
        let severities: [InsightSeverity] = [.warning, .warning, .success, .success, .info]
        
        return (0..<min(count, types.count)).map { i in
            mock(insightType: types[i], severity: severities[i], userId: userId)
        }
    }
}
#endif
