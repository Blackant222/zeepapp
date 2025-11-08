//
//  UserProfile.swift
//  zeep
//
//  SwiftData Model for User Profile
//  Stores user information and preferences
//

import Foundation
import SwiftData

// MARK: - User Profile Model

@Model
final class UserProfile {
    // MARK: - Properties
    
    /// Unique identifier
    var id: UUID
    
    /// User's phone number (primary identifier)
    var phoneNumber: String
    
    /// Phone verification status
    var phoneVerified: Bool
    
    /// Email address (optional)
    var email: String?
    
    /// Display name
    var displayName: String
    
    /// Date of birth
    var birthdate: Date
    
    /// Gender
    var gender: String
    
    /// Locale preference (e.g., "fa_IR", "en_US")
    var locale: String
    
    /// Timezone
    var timezone: String
    
    /// Preferred numeral system (western or persian)
    var preferredNumeralSystem: String
    
    /// Onboarding completion status
    var onboardingCompleted: Bool
    
    /// Account creation date
    var createdAt: Date
    
    /// Last login date
    var lastLogin: Date
    
    /// Profile picture URL (optional)
    var profilePictureURL: String?
    
    // MARK: - Health Data
    
    /// Height in centimeters
    var heightCm: Double?
    
    /// Weight in kilograms
    var weightKg: Double?
    
    /// Activity level
    var activityLevel: String
    
    /// Primary health goals (JSON array)
    var primaryGoals: String
    
    /// Top health conditions (JSON array)
    var topHealthConditions: String
    
    /// Current medications (text)
    var medicationList: String?
    
    // MARK: - Onboarding Survey
    
    /// Why user is using the app
    var whyUseApp: String?
    
    /// Main health goal
    var mainGoal: String?
    
    /// Preferred intervention types (JSON array)
    var preferredInterventions: String?
    
    /// Current medical advice
    var currentMedicalAdvice: String?
    
    // MARK: - Computed Properties
    
    /// Age calculated from birthdate
    var age: Int {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: birthdate, to: Date())
        return ageComponents.year ?? 0
    }
    
    /// Gender enum
    var genderEnum: Gender {
        return Gender(rawValue: gender) ?? .other
    }
    
    /// Activity level enum
    var activityLevelEnum: ActivityLevel {
        return ActivityLevel(rawValue: activityLevel) ?? .sedentary
    }
    
    /// Parsed primary goals
    var parsedPrimaryGoals: [HealthGoal] {
        guard let data = primaryGoals.data(using: .utf8),
              let goals = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return goals.compactMap { HealthGoal(rawValue: $0) }
    }
    
    /// Parsed health conditions
    var parsedHealthConditions: [HealthCondition] {
        guard let data = topHealthConditions.data(using: .utf8),
              let conditions = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return conditions.compactMap { HealthCondition(rawValue: $0) }
    }
    
    /// Parsed preferred interventions
    var parsedPreferredInterventions: [InterventionType] {
        guard let interventionsString = preferredInterventions,
              let data = interventionsString.data(using: .utf8),
              let interventions = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return interventions.compactMap { InterventionType(rawValue: $0) }
    }
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        phoneNumber: String,
        phoneVerified: Bool = false,
        email: String? = nil,
        displayName: String,
        birthdate: Date,
        gender: Gender,
        locale: String = "fa_IR",
        timezone: String = TimeZone.current.identifier,
        preferredNumeralSystem: String = "persian",
        onboardingCompleted: Bool = false,
        heightCm: Double? = nil,
        weightKg: Double? = nil,
        activityLevel: ActivityLevel = .sedentary,
        primaryGoals: [HealthGoal] = [],
        topHealthConditions: [HealthCondition] = [],
        medicationList: String? = nil
    ) {
        self.id = id
        self.phoneNumber = phoneNumber
        self.phoneVerified = phoneVerified
        self.email = email
        self.displayName = displayName
        self.birthdate = birthdate
        self.gender = gender.rawValue
        self.locale = locale
        self.timezone = timezone
        self.preferredNumeralSystem = preferredNumeralSystem
        self.onboardingCompleted = onboardingCompleted
        self.createdAt = Date()
        self.lastLogin = Date()
        self.heightCm = heightCm
        self.weightKg = weightKg
        self.activityLevel = activityLevel.rawValue
        
        // Encode arrays to JSON strings
        if let goalsData = try? JSONEncoder().encode(primaryGoals.map { $0.rawValue }),
           let goalsString = String(data: goalsData, encoding: .utf8) {
            self.primaryGoals = goalsString
        } else {
            self.primaryGoals = "[]"
        }
        
        if let conditionsData = try? JSONEncoder().encode(topHealthConditions.map { $0.rawValue }),
           let conditionsString = String(data: conditionsData, encoding: .utf8) {
            self.topHealthConditions = conditionsString
        } else {
            self.topHealthConditions = "[]"
        }
        
        self.medicationList = medicationList
    }
    
    // MARK: - Helper Methods
    
    /// Update last login timestamp
    func updateLastLogin() {
        lastLogin = Date()
    }
    
    /// Mark onboarding as completed
    func completeOnboarding() {
        onboardingCompleted = true
    }
    
    /// Calculate BMI if height and weight are available
    var bmi: Double? {
        guard let height = heightCm, let weight = weightKg, height > 0 else {
            return nil
        }
        let heightInMeters = height / 100.0
        return weight / (heightInMeters * heightInMeters)
    }
}

// MARK: - Gender Enum

enum Gender: String, Codable, CaseIterable {
    case male = "male"
    case female = "female"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        case .other: return "Other"
        }
    }
    
    var persianName: String {
        switch self {
        case .male: return "مرد"
        case .female: return "زن"
        case .other: return "سایر"
        }
    }
}

// MARK: - Activity Level Enum

enum ActivityLevel: String, Codable, CaseIterable {
    case sedentary = "sedentary"
    case light = "light"
    case moderate = "moderate"
    case active = "active"
    case veryActive = "very_active"
    
    var displayName: String {
        switch self {
        case .sedentary: return "Sedentary"
        case .light: return "Lightly Active"
        case .moderate: return "Moderately Active"
        case .active: return "Active"
        case .veryActive: return "Very Active"
        }
    }
    
    var persianName: String {
        switch self {
        case .sedentary: return "کم‌تحرک"
        case .light: return "فعالیت کم"
        case .moderate: return "فعالیت متوسط"
        case .active: return "فعال"
        case .veryActive: return "بسیار فعال"
        }
    }
    
    var description: String {
        switch self {
        case .sedentary: return "Little or no exercise"
        case .light: return "Light exercise 1-3 days/week"
        case .moderate: return "Moderate exercise 3-5 days/week"
        case .active: return "Hard exercise 6-7 days/week"
        case .veryActive: return "Very hard exercise & physical job"
        }
    }
    
    var persianDescription: String {
        switch self {
        case .sedentary: return "بدون ورزش یا ورزش بسیار کم"
        case .light: return "ورزش سبک ۱-۳ روز در هفته"
        case .moderate: return "ورزش متوسط ۳-۵ روز در هفته"
        case .active: return "ورزش سنگین ۶-۷ روز در هفته"
        case .veryActive: return "ورزش بسیار سنگین و کار فیزیکی"
        }
    }
}

// MARK: - Health Goal Enum

enum HealthGoal: String, Codable, CaseIterable {
    case weightLoss = "weight_loss"
    case muscleGain = "muscle_gain"
    case stressReduce = "stress_reduce"
    case sleepImprove = "sleep_improve"
    case generalHealth = "general_health"
    case heartHealth = "heart_health"
    case energyBoost = "energy_boost"
    case fitnessImprove = "fitness_improve"
    
    var displayName: String {
        switch self {
        case .weightLoss: return "Weight Loss"
        case .muscleGain: return "Muscle Gain"
        case .stressReduce: return "Reduce Stress"
        case .sleepImprove: return "Improve Sleep"
        case .generalHealth: return "General Health"
        case .heartHealth: return "Heart Health"
        case .energyBoost: return "Boost Energy"
        case .fitnessImprove: return "Improve Fitness"
        }
    }
    
    var persianName: String {
        switch self {
        case .weightLoss: return "کاهش وزن"
        case .muscleGain: return "افزایش عضله"
        case .stressReduce: return "کاهش استرس"
        case .sleepImprove: return "بهبود خواب"
        case .generalHealth: return "سلامت عمومی"
        case .heartHealth: return "سلامت قلب"
        case .energyBoost: return "افزایش انرژی"
        case .fitnessImprove: return "بهبود آمادگی جسمانی"
        }
    }
    
    var icon: String {
        switch self {
        case .weightLoss: return "scalemass.fill"
        case .muscleGain: return "figure.strengthtraining.traditional"
        case .stressReduce: return "brain.head.profile"
        case .sleepImprove: return "bed.double.fill"
        case .generalHealth: return "heart.fill"
        case .heartHealth: return "heart.circle.fill"
        case .energyBoost: return "bolt.fill"
        case .fitnessImprove: return "figure.run"
        }
    }
}

// MARK: - Health Condition Enum

enum HealthCondition: String, Codable, CaseIterable {
    case hypertension = "hypertension"
    case diabetes = "diabetes"
    case highCholesterol = "high_cholesterol"
    case thyroidDisorder = "thyroid_disorder"
    case asthma = "asthma"
    case anxietyDepression = "anxiety_depression"
    case gerd = "gerd"
    case sleepApnea = "sleep_apnea"
    case pcos = "pcos"
    case osteoarthritis = "osteoarthritis"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .hypertension: return "Hypertension"
        case .diabetes: return "Diabetes"
        case .highCholesterol: return "High Cholesterol"
        case .thyroidDisorder: return "Thyroid Disorder"
        case .asthma: return "Asthma"
        case .anxietyDepression: return "Anxiety/Depression"
        case .gerd: return "GERD"
        case .sleepApnea: return "Sleep Apnea"
        case .pcos: return "PCOS"
        case .osteoarthritis: return "Osteoarthritis"
        case .other: return "Other"
        }
    }
    
    var persianName: String {
        switch self {
        case .hypertension: return "فشار خون بالا"
        case .diabetes: return "دیابت"
        case .highCholesterol: return "کلسترول بالا"
        case .thyroidDisorder: return "اختلال تیروئید"
        case .asthma: return "آسم"
        case .anxietyDepression: return "اضطراب/افسردگی"
        case .gerd: return "ریفلاکس معده"
        case .sleepApnea: return "آپنه خواب"
        case .pcos: return "سندرم تخمدان پلی‌کیستیک"
        case .osteoarthritis: return "آرتروز"
        case .other: return "سایر"
        }
    }
}

// MARK: - Intervention Type Enum

enum InterventionType: String, Codable, CaseIterable {
    case breathing = "breathing"
    case workouts = "workouts"
    case sleepHygiene = "sleep_hygiene"
    case nutrition = "nutrition"
    case meditation = "meditation"
    case walking = "walking"
    case stretching = "stretching"
    
    var displayName: String {
        switch self {
        case .breathing: return "Breathing Exercises"
        case .workouts: return "Workouts"
        case .sleepHygiene: return "Sleep Hygiene"
        case .nutrition: return "Nutrition"
        case .meditation: return "Meditation"
        case .walking: return "Walking"
        case .stretching: return "Stretching"
        }
    }
    
    var persianName: String {
        switch self {
        case .breathing: return "تمرینات تنفسی"
        case .workouts: return "تمرینات ورزشی"
        case .sleepHygiene: return "بهداشت خواب"
        case .nutrition: return "تغذیه"
        case .meditation: return "مدیتیشن"
        case .walking: return "پیاده‌روی"
        case .stretching: return "کشش"
        }
    }
    
    var icon: String {
        switch self {
        case .breathing: return "wind"
        case .workouts: return "figure.run"
        case .sleepHygiene: return "bed.double.fill"
        case .nutrition: return "fork.knife"
        case .meditation: return "brain.head.profile"
        case .walking: return "figure.walk"
        case .stretching: return "figure.flexibility"
        }
    }
}

// MARK: - Mock Data

#if DEBUG
extension UserProfile {
    /// Create a mock user profile for testing
    static func mock(
        displayName: String = "کاربر تست",
        gender: Gender = .male,
        age: Int = 30
    ) -> UserProfile {
        let birthdate = Calendar.current.date(byAdding: .year, value: -age, to: Date()) ?? Date()
        
        return UserProfile(
            phoneNumber: "+989123456789",
            phoneVerified: true,
            email: "test@zeep.app",
            displayName: displayName,
            birthdate: birthdate,
            gender: gender,
            onboardingCompleted: true,
            heightCm: 175,
            weightKg: 75,
            activityLevel: .moderate,
            primaryGoals: [.generalHealth, .stressReduce],
            topHealthConditions: []
        )
    }
}
#endif
