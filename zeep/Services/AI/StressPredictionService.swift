//
//  StressPredictionService.swift
//  zeep
//
//  On-Device Stress Prediction Service
//  Implements stress detection algorithm using HR, HRV, activity, and sleep
//

import Foundation

// MARK: - Stress Prediction Service

@MainActor
class StressPredictionService: ObservableObject {
    // MARK: - Properties
    
    static let shared = StressPredictionService()
    
    // Model weights (can be tuned based on user data)
    private var w0: Double = 0.0  // Bias
    private var w1: Double = 0.3  // Heart rate weight
    private var w2: Double = 0.4  // HRV weight (negative correlation)
    private var w3: Double = 0.2  // Activity intensity weight
    private var w4: Double = 0.1  // Sleep debt weight
    
    // Baseline values for normalization
    private var baselineHR: Double = 70.0
    private var baselineHRV: Double = 50.0
    
    // MARK: - Initialization
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// Predict stress level from health data
    /// - Parameters:
    ///   - heartRate: Current heart rate (BPM)
    ///   - hrv: Heart rate variability (ms)
    ///   - activityIntensity: Activity intensity (0-1 scale)
    ///   - sleepDebt: Hours of sleep debt
    /// - Returns: Stress probability (0.0 to 1.0)
    func predictStress(
        heartRate: Double,
        hrv: Double,
        activityIntensity: Double = 0.0,
        sleepDebt: Double = 0.0
    ) -> StressPrediction {
        // Normalize inputs (z-scores)
        let zHR = (heartRate - baselineHR) / 10.0
        let zHRV = (hrv - baselineHRV) / 10.0
        
        // Calculate stress score using formula from spec:
        // S = w0 + w1*zHR - w2*zHRV + w3*activity + w4*sleepDebt
        let stressScore = w0 + (w1 * zHR) - (w2 * zHRV) + (w3 * activityIntensity) + (w4 * sleepDebt)
        
        // Apply sigmoid to get probability
        let probability = sigmoid(stressScore)
        
        // Determine stress level
        let level = getStressLevel(probability: probability)
        
        // Generate recommendation
        let recommendation = getRecommendation(level: level, hrv: hrv, sleepDebt: sleepDebt)
        
        return StressPrediction(
            probability: probability,
            level: level,
            confidence: calculateConfidence(heartRate: heartRate, hrv: hrv),
            recommendation: recommendation,
            factors: identifyFactors(
                heartRate: heartRate,
                hrv: hrv,
                activityIntensity: activityIntensity,
                sleepDebt: sleepDebt
            )
        )
    }
    
    /// Update baseline values based on user's historical data
    func updateBaselines(samples: [HealthSample]) {
        let hrSamples = samples.filter { $0.metricType == HealthMetricType.heartRate.rawValue }
        let hrvSamples = samples.filter { $0.metricType == HealthMetricType.heartRateVariability.rawValue }
        
        if let avgHR = HealthSample.average(samples: hrSamples) {
            baselineHR = avgHR
        }
        
        if let avgHRV = HealthSample.average(samples: hrvSamples) {
            baselineHRV = avgHRV
        }
    }
    
    // MARK: - Private Methods
    
    private func sigmoid(_ x: Double) -> Double {
        return 1.0 / (1.0 + exp(-x))
    }
    
    private func getStressLevel(probability: Double) -> StressLevel {
        switch probability {
        case 0.0..<0.3:
            return .low
        case 0.3..<0.5:
            return .mild
        case 0.5..<0.7:
            return .moderate
        case 0.7..<0.85:
            return .high
        default:
            return .severe
        }
    }
    
    private func calculateConfidence(heartRate: Double, hrv: Double) -> Double {
        // Higher confidence when values are within normal ranges
        let hrConfidence = heartRate > 40 && heartRate < 120 ? 1.0 : 0.7
        let hrvConfidence = hrv > 20 && hrv < 100 ? 1.0 : 0.7
        return (hrConfidence + hrvConfidence) / 2.0
    }
    
    private func getRecommendation(level: StressLevel, hrv: Double, sleepDebt: Double) -> String {
        switch level {
        case .low:
            return "سطح استرس شما پایین است. به همین روال ادامه دهید!"
        case .mild:
            return "استرس خفیف شناسایی شد. ۵ دقیقه تنفس عمیق توصیه می‌شود."
        case .moderate:
            if sleepDebt > 2 {
                return "استرس متوسط با کمبود خواب. امشب زودتر بخوابید."
            } else if hrv < 40 {
                return "استرس متوسط با HRV پایین. ۱۰ دقیقه مدیتیشن انجام دهید."
            } else {
                return "استرس متوسط شناسایی شد. یک پیاده‌روی کوتاه می‌تواند کمک کند."
            }
        case .high:
            return "سطح استرس بالا. استراحت کنید و از فعالیت‌های سنگین اجتناب کنید."
        case .severe:
            return "استرس شدید شناسایی شد. در صورت ادامه، با پزشک مشورت کنید."
        }
    }
    
    private func identifyFactors(
        heartRate: Double,
        hrv: Double,
        activityIntensity: Double,
        sleepDebt: Double
    ) -> [StressFactor] {
        var factors: [StressFactor] = []
        
        if heartRate > baselineHR + 10 {
            factors.append(.elevatedHeartRate)
        }
        
        if hrv < baselineHRV - 10 {
            factors.append(.lowHRV)
        }
        
        if activityIntensity > 0.7 {
            factors.append(.highActivity)
        }
        
        if sleepDebt > 2 {
            factors.append(.sleepDeprivation)
        }
        
        return factors
    }
}

// MARK: - Stress Prediction Result

struct StressPrediction {
    let probability: Double
    let level: StressLevel
    let confidence: Double
    let recommendation: String
    let factors: [StressFactor]
    
    var shouldTriggerNudge: Bool {
        return probability > 0.7
    }
}

// MARK: - Stress Level Enum

enum StressLevel: String, Codable {
    case low = "low"
    case mild = "mild"
    case moderate = "moderate"
    case high = "high"
    case severe = "severe"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .mild: return "Mild"
        case .moderate: return "Moderate"
        case .high: return "High"
        case .severe: return "Severe"
        }
    }
    
    var persianName: String {
        switch self {
        case .low: return "پایین"
        case .mild: return "خفیف"
        case .moderate: return "متوسط"
        case .high: return "بالا"
        case .severe: return "شدید"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "zeepSuccess"
        case .mild: return "zeepInfo"
        case .moderate: return "zeepWarning"
        case .high, .severe: return "zeepError"
        }
    }
}

// MARK: - Stress Factor Enum

enum StressFactor: String, Codable {
    case elevatedHeartRate = "elevated_hr"
    case lowHRV = "low_hrv"
    case highActivity = "high_activity"
    case sleepDeprivation = "sleep_deprivation"
    
    var displayName: String {
        switch self {
        case .elevatedHeartRate: return "Elevated Heart Rate"
        case .lowHRV: return "Low HRV"
        case .highActivity: return "High Activity"
        case .sleepDeprivation: return "Sleep Deprivation"
        }
    }
    
    var persianName: String {
        switch self {
        case .elevatedHeartRate: return "ضربان قلب بالا"
        case .lowHRV: return "HRV پایین"
        case .highActivity: return "فعالیت زیاد"
        case .sleepDeprivation: return "کمبود خواب"
        }
    }
}

// MARK: - Mock Testing

#if DEBUG
extension StressPredictionService {
    func testPrediction() {
        // Test case 1: Low stress
        let lowStress = predictStress(heartRate: 65, hrv: 55, activityIntensity: 0.3, sleepDebt: 0)
        print("Low Stress Test: \(lowStress.level.persianName) - \(lowStress.probability)")
        
        // Test case 2: High stress
        let highStress = predictStress(heartRate: 90, hrv: 30, activityIntensity: 0.8, sleepDebt: 3)
        print("High Stress Test: \(highStress.level.persianName) - \(highStress.probability)")
        
        // Test case 3: Moderate stress
        let moderateStress = predictStress(heartRate: 78, hrv: 42, activityIntensity: 0.5, sleepDebt: 1.5)
        print("Moderate Stress Test: \(moderateStress.level.persianName) - \(moderateStress.probability)")
    }
}
#endif
