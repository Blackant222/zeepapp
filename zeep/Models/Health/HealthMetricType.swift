//
//  HealthMetricType.swift
//  zeep
//
//  Health Metric Type Definitions
//  Defines all supported HealthKit metric types
//

import Foundation
import HealthKit

// MARK: - Health Metric Type

enum HealthMetricType: String, Codable, CaseIterable {
    // Heart Metrics
    case heartRate = "heart_rate"
    case heartRateVariability = "hrv"
    case restingHeartRate = "resting_heart_rate"
    case walkingHeartRateAverage = "walking_heart_rate"
    
    // Activity Metrics
    case steps = "steps"
    case distance = "distance"
    case activeEnergyBurned = "active_energy"
    case basalEnergyBurned = "basal_energy"
    case exerciseTime = "exercise_time"
    case standTime = "stand_time"
    case flightsClimbed = "flights_climbed"
    
    // Sleep Metrics
    case sleepAnalysis = "sleep"
    case timeInBed = "time_in_bed"
    case timeAsleep = "time_asleep"
    
    // Body Measurements
    case bodyMass = "weight"
    case height = "height"
    case bodyMassIndex = "bmi"
    case bodyFatPercentage = "body_fat"
    
    // Vital Signs
    case bloodPressureSystolic = "blood_pressure_systolic"
    case bloodPressureDiastolic = "blood_pressure_diastolic"
    case oxygenSaturation = "oxygen_saturation"
    case bodyTemperature = "body_temperature"
    case respiratoryRate = "respiratory_rate"
    
    // Reproductive Health (Women)
    case menstrualFlow = "menstrual_flow"
    case ovulationTestResult = "ovulation_test"
    case cervicalMucusQuality = "cervical_mucus"
    case basalBodyTemperature = "basal_temperature"
    case sexualActivity = "sexual_activity"
    
    // Workouts
    case workout = "workout"
    
    // MARK: - HealthKit Identifier
    
    var healthKitIdentifier: HKQuantityTypeIdentifier? {
        switch self {
        case .heartRate:
            return .heartRate
        case .heartRateVariability:
            return .heartRateVariabilitySDNN
        case .restingHeartRate:
            return .restingHeartRate
        case .walkingHeartRateAverage:
            return .walkingHeartRateAverage
        case .steps:
            return .stepCount
        case .distance:
            return .distanceWalkingRunning
        case .activeEnergyBurned:
            return .activeEnergyBurned
        case .basalEnergyBurned:
            return .basalEnergyBurned
        case .exerciseTime:
            return .appleExerciseTime
        case .standTime:
            return .appleStandTime
        case .flightsClimbed:
            return .flightsClimbed
        case .bodyMass:
            return .bodyMass
        case .height:
            return .height
        case .bodyMassIndex:
            return .bodyMassIndex
        case .bodyFatPercentage:
            return .bodyFatPercentage
        case .bloodPressureSystolic:
            return .bloodPressureSystolic
        case .bloodPressureDiastolic:
            return .bloodPressureDiastolic
        case .oxygenSaturation:
            return .oxygenSaturation
        case .bodyTemperature:
            return .bodyTemperature
        case .respiratoryRate:
            return .respiratoryRate
        case .basalBodyTemperature:
            return .basalBodyTemperature
        default:
            return nil
        }
    }
    
    var healthKitCategoryIdentifier: HKCategoryTypeIdentifier? {
        switch self {
        case .sleepAnalysis:
            return .sleepAnalysis
        case .menstrualFlow:
            return .menstrualFlow
        case .ovulationTestResult:
            return .ovulationTestResult
        case .cervicalMucusQuality:
            return .cervicalMucusQuality
        case .sexualActivity:
            return .sexualActivity
        default:
            return nil
        }
    }
    
    // MARK: - Display Properties
    
    var displayName: String {
        switch self {
        case .heartRate:
            return "Heart Rate"
        case .heartRateVariability:
            return "HRV"
        case .restingHeartRate:
            return "Resting HR"
        case .walkingHeartRateAverage:
            return "Walking HR"
        case .steps:
            return "Steps"
        case .distance:
            return "Distance"
        case .activeEnergyBurned:
            return "Active Energy"
        case .basalEnergyBurned:
            return "Basal Energy"
        case .exerciseTime:
            return "Exercise Time"
        case .standTime:
            return "Stand Time"
        case .flightsClimbed:
            return "Flights Climbed"
        case .sleepAnalysis:
            return "Sleep"
        case .timeInBed:
            return "Time in Bed"
        case .timeAsleep:
            return "Time Asleep"
        case .bodyMass:
            return "Weight"
        case .height:
            return "Height"
        case .bodyMassIndex:
            return "BMI"
        case .bodyFatPercentage:
            return "Body Fat"
        case .bloodPressureSystolic:
            return "Blood Pressure (Systolic)"
        case .bloodPressureDiastolic:
            return "Blood Pressure (Diastolic)"
        case .oxygenSaturation:
            return "Oxygen Saturation"
        case .bodyTemperature:
            return "Body Temperature"
        case .respiratoryRate:
            return "Respiratory Rate"
        case .menstrualFlow:
            return "Menstrual Flow"
        case .ovulationTestResult:
            return "Ovulation Test"
        case .cervicalMucusQuality:
            return "Cervical Mucus"
        case .basalBodyTemperature:
            return "Basal Temperature"
        case .sexualActivity:
            return "Sexual Activity"
        case .workout:
            return "Workout"
        }
    }
    
    var persianName: String {
        switch self {
        case .heartRate:
            return "ضربان قلب"
        case .heartRateVariability:
            return "تنوع ضربان قلب"
        case .restingHeartRate:
            return "ضربان قلب استراحت"
        case .walkingHeartRateAverage:
            return "ضربان قلب راه رفتن"
        case .steps:
            return "قدم‌ها"
        case .distance:
            return "مسافت"
        case .activeEnergyBurned:
            return "انرژی فعال"
        case .basalEnergyBurned:
            return "انرژی پایه"
        case .exerciseTime:
            return "زمان تمرین"
        case .standTime:
            return "زمان ایستادن"
        case .flightsClimbed:
            return "پله‌ها"
        case .sleepAnalysis:
            return "خواب"
        case .timeInBed:
            return "زمان در تخت"
        case .timeAsleep:
            return "زمان خواب"
        case .bodyMass:
            return "وزن"
        case .height:
            return "قد"
        case .bodyMassIndex:
            return "شاخص توده بدنی"
        case .bodyFatPercentage:
            return "درصد چربی"
        case .bloodPressureSystolic:
            return "فشار خون (سیستولیک)"
        case .bloodPressureDiastolic:
            return "فشار خون (دیاستولیک)"
        case .oxygenSaturation:
            return "اشباع اکسیژن"
        case .bodyTemperature:
            return "دمای بدن"
        case .respiratoryRate:
            return "تعداد تنفس"
        case .menstrualFlow:
            return "جریان قاعدگی"
        case .ovulationTestResult:
            return "تست تخمک‌گذاری"
        case .cervicalMucusQuality:
            return "کیفیت مخاط دهانه رحم"
        case .basalBodyTemperature:
            return "دمای پایه بدن"
        case .sexualActivity:
            return "فعالیت جنسی"
        case .workout:
            return "تمرین"
        }
    }
    
    var icon: String {
        switch self {
        case .heartRate, .restingHeartRate, .walkingHeartRateAverage:
            return "heart.fill"
        case .heartRateVariability:
            return "waveform.path.ecg"
        case .steps:
            return "figure.walk"
        case .distance:
            return "location.fill"
        case .activeEnergyBurned, .basalEnergyBurned:
            return "flame.fill"
        case .exerciseTime:
            return "timer"
        case .standTime:
            return "figure.stand"
        case .flightsClimbed:
            return "figure.stairs"
        case .sleepAnalysis, .timeInBed, .timeAsleep:
            return "bed.double.fill"
        case .bodyMass:
            return "scalemass.fill"
        case .height:
            return "ruler.fill"
        case .bodyMassIndex, .bodyFatPercentage:
            return "person.fill"
        case .bloodPressureSystolic, .bloodPressureDiastolic:
            return "heart.text.square.fill"
        case .oxygenSaturation:
            return "lungs.fill"
        case .bodyTemperature, .basalBodyTemperature:
            return "thermometer"
        case .respiratoryRate:
            return "wind"
        case .menstrualFlow:
            return "drop.fill"
        case .ovulationTestResult:
            return "testtube.2"
        case .cervicalMucusQuality:
            return "drop.circle.fill"
        case .sexualActivity:
            return "heart.circle.fill"
        case .workout:
            return "figure.run"
        }
    }
    
    var color: String {
        switch self {
        case .heartRate, .restingHeartRate, .walkingHeartRateAverage, .heartRateVariability:
            return "zeepError" // Red
        case .steps, .distance, .flightsClimbed:
            return "zeepSuccess" // Green
        case .activeEnergyBurned, .basalEnergyBurned:
            return "zeepWarning" // Orange
        case .sleepAnalysis, .timeInBed, .timeAsleep:
            return "zeepInfo" // Blue
        case .menstrualFlow, .ovulationTestResult, .cervicalMucusQuality, .sexualActivity:
            return "zeepPurple" // Purple
        default:
            return "zeepSoftGrey" // Grey
        }
    }
    
    var unit: String {
        switch self {
        case .heartRate, .restingHeartRate, .walkingHeartRateAverage:
            return "BPM"
        case .heartRateVariability:
            return "ms"
        case .steps:
            return "steps"
        case .distance:
            return "km"
        case .activeEnergyBurned, .basalEnergyBurned:
            return "kcal"
        case .exerciseTime, .standTime:
            return "min"
        case .flightsClimbed:
            return "floors"
        case .sleepAnalysis, .timeInBed, .timeAsleep:
            return "hours"
        case .bodyMass:
            return "kg"
        case .height:
            return "cm"
        case .bodyMassIndex:
            return "BMI"
        case .bodyFatPercentage:
            return "%"
        case .bloodPressureSystolic, .bloodPressureDiastolic:
            return "mmHg"
        case .oxygenSaturation:
            return "%"
        case .bodyTemperature, .basalBodyTemperature:
            return "°C"
        case .respiratoryRate:
            return "breaths/min"
        default:
            return ""
        }
    }
    
    // MARK: - Category
    
    var category: MetricCategory {
        switch self {
        case .heartRate, .heartRateVariability, .restingHeartRate, .walkingHeartRateAverage:
            return .heart
        case .steps, .distance, .activeEnergyBurned, .basalEnergyBurned, .exerciseTime, .standTime, .flightsClimbed, .workout:
            return .activity
        case .sleepAnalysis, .timeInBed, .timeAsleep:
            return .sleep
        case .bodyMass, .height, .bodyMassIndex, .bodyFatPercentage:
            return .body
        case .bloodPressureSystolic, .bloodPressureDiastolic, .oxygenSaturation, .bodyTemperature, .respiratoryRate:
            return .vitals
        case .menstrualFlow, .ovulationTestResult, .cervicalMucusQuality, .basalBodyTemperature, .sexualActivity:
            return .reproductive
        }
    }
    
    enum MetricCategory: String, Codable {
        case heart = "heart"
        case activity = "activity"
        case sleep = "sleep"
        case body = "body"
        case vitals = "vitals"
        case reproductive = "reproductive"
        
        var displayName: String {
            switch self {
            case .heart: return "Heart"
            case .activity: return "Activity"
            case .sleep: return "Sleep"
            case .body: return "Body"
            case .vitals: return "Vitals"
            case .reproductive: return "Reproductive"
            }
        }
        
        var persianName: String {
            switch self {
            case .heart: return "قلب"
            case .activity: return "فعالیت"
            case .sleep: return "خواب"
            case .body: return "بدن"
            case .vitals: return "علائم حیاتی"
            case .reproductive: return "باروری"
            }
        }
    }
}

// MARK: - Metric Value Formatter

extension HealthMetricType {
    /// Format value for display
    func formatValue(_ value: Double, usePersianNumerals: Bool = true) -> String {
        let formatted: String
        
        switch self {
        case .heartRate, .restingHeartRate, .walkingHeartRateAverage, .steps, .flightsClimbed:
            formatted = String(format: "%.0f", value)
        case .heartRateVariability, .respiratoryRate:
            formatted = String(format: "%.0f", value)
        case .distance:
            formatted = String(format: "%.2f", value)
        case .activeEnergyBurned, .basalEnergyBurned:
            formatted = String(format: "%.0f", value)
        case .exerciseTime, .standTime:
            formatted = String(format: "%.0f", value)
        case .sleepAnalysis, .timeInBed, .timeAsleep:
            formatted = String(format: "%.1f", value)
        case .bodyMass:
            formatted = String(format: "%.1f", value)
        case .height:
            formatted = String(format: "%.0f", value)
        case .bodyMassIndex:
            formatted = String(format: "%.1f", value)
        case .bodyFatPercentage, .oxygenSaturation:
            formatted = String(format: "%.1f", value)
        case .bloodPressureSystolic, .bloodPressureDiastolic:
            formatted = String(format: "%.0f", value)
        case .bodyTemperature, .basalBodyTemperature:
            formatted = String(format: "%.1f", value)
        default:
            formatted = String(format: "%.1f", value)
        }
        
        return usePersianNumerals ? PersianNumberFormatter.toPersian(formatted) : formatted
    }
}
