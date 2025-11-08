//
//  ActionPlan.swift
//  zeep
//
//  SwiftData Model for Daily Action Plans
//  Stores personalized daily action items and tracks adherence
//

import Foundation
import SwiftData

// MARK: - Action Plan Model

@Model
final class ActionPlan {
    // MARK: - Properties
    
    /// Unique identifier
    var id: UUID
    
    /// User identifier
    var userId: String
    
    /// Date this plan is for
    var date: Date
    
    /// Plan title
    var title: String
    
    /// Plan description
    var planDescription: String?
    
    /// Action items (JSON array)
    var itemsJson: String
    
    /// Overall completion percentage (0-100)
    var completionPercentage: Double
    
    /// Whether plan is active
    var isActive: Bool
    
    /// Insight IDs that generated this plan (JSON array)
    var sourceInsightIds: String
    
    /// Creation timestamp
    var createdAt: Date
    
    /// Last modified timestamp
    var modifiedAt: Date
    
    // MARK: - Computed Properties
    
    /// Parsed action items
    var items: [ActionItem] {
        get {
            guard let data = itemsJson.data(using: .utf8),
                  let decoded = try? JSONDecoder().decode([ActionItem].self, from: data) else {
                return []
            }
            return decoded
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue),
               let jsonString = String(data: encoded, encoding: .utf8) {
                itemsJson = jsonString
                updateCompletionPercentage()
                modifiedAt = Date()
            }
        }
    }
    
    /// Number of completed items
    var completedItemsCount: Int {
        return items.filter { $0.completed }.count
    }
    
    /// Total number of items
    var totalItemsCount: Int {
        return items.count
    }
    
    /// Check if all items are completed
    var isFullyCompleted: Bool {
        return !items.isEmpty && items.allSatisfy { $0.completed }
    }
    
    /// Parsed source insight IDs
    var parsedSourceInsightIds: [String] {
        guard let data = sourceInsightIds.data(using: .utf8),
              let ids = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return ids
    }
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        userId: String,
        date: Date,
        title: String,
        planDescription: String? = nil,
        items: [ActionItem] = [],
        sourceInsightIds: [String] = []
    ) {
        self.id = id
        self.userId = userId
        self.date = date
        self.title = title
        self.planDescription = planDescription
        self.completionPercentage = 0
        self.isActive = true
        self.createdAt = Date()
        self.modifiedAt = Date()
        
        // Encode items to JSON
        if let itemsData = try? JSONEncoder().encode(items),
           let itemsString = String(data: itemsData, encoding: .utf8) {
            self.itemsJson = itemsString
        } else {
            self.itemsJson = "[]"
        }
        
        // Encode insight IDs to JSON
        if let idsData = try? JSONEncoder().encode(sourceInsightIds),
           let idsString = String(data: idsData, encoding: .utf8) {
            self.sourceInsightIds = idsString
        } else {
            self.sourceInsightIds = "[]"
        }
        
        updateCompletionPercentage()
    }
    
    // MARK: - Helper Methods
    
    /// Update completion percentage based on items
    private func updateCompletionPercentage() {
        guard totalItemsCount > 0 else {
            completionPercentage = 0
            return
        }
        completionPercentage = (Double(completedItemsCount) / Double(totalItemsCount)) * 100
    }
    
    /// Add a new action item
    func addItem(_ item: ActionItem) {
        var currentItems = items
        currentItems.append(item)
        items = currentItems
    }
    
    /// Remove an action item
    func removeItem(at index: Int) {
        var currentItems = items
        guard index < currentItems.count else { return }
        currentItems.remove(at: index)
        items = currentItems
    }
    
    /// Mark item as completed
    func completeItem(at index: Int) {
        var currentItems = items
        guard index < currentItems.count else { return }
        currentItems[index].completed = true
        currentItems[index].completedAt = Date()
        items = currentItems
    }
    
    /// Mark item as incomplete
    func uncompleteItem(at index: Int) {
        var currentItems = items
        guard index < currentItems.count else { return }
        currentItems[index].completed = false
        currentItems[index].completedAt = nil
        items = currentItems
    }
    
    /// Deactivate plan
    func deactivate() {
        isActive = false
        modifiedAt = Date()
    }
}

// MARK: - Action Item Model

struct ActionItem: Codable, Identifiable {
    var id: UUID
    var title: String
    var description: String?
    var actionType: ActionType
    var scheduledTime: Date?
    var duration: Int? // in minutes
    var completed: Bool
    var completedAt: Date?
    var skipped: Bool
    var skippedReason: String?
    var difficulty: ActionDifficulty
    var priority: ActionPriority
    var reminderEnabled: Bool
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String? = nil,
        actionType: ActionType,
        scheduledTime: Date? = nil,
        duration: Int? = nil,
        difficulty: ActionDifficulty = .medium,
        priority: ActionPriority = .medium,
        reminderEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.actionType = actionType
        self.scheduledTime = scheduledTime
        self.duration = duration
        self.completed = false
        self.completedAt = nil
        self.skipped = false
        self.skippedReason = nil
        self.difficulty = difficulty
        self.priority = priority
        self.reminderEnabled = reminderEnabled
    }
    
    /// Mark as completed
    mutating func complete() {
        completed = true
        completedAt = Date()
    }
    
    /// Mark as skipped
    mutating func skip(reason: String? = nil) {
        skipped = true
        skippedReason = reason
    }
}

// MARK: - Action Type Enum

enum ActionType: String, Codable, CaseIterable {
    case breathing = "breathing"
    case meditation = "meditation"
    case exercise = "exercise"
    case walking = "walking"
    case stretching = "stretching"
    case hydration = "hydration"
    case nutrition = "nutrition"
    case sleep = "sleep"
    case rest = "rest"
    case journaling = "journaling"
    case socialConnection = "social_connection"
    case outdoorTime = "outdoor_time"
    case screenBreak = "screen_break"
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .breathing: return "Breathing Exercise"
        case .meditation: return "Meditation"
        case .exercise: return "Exercise"
        case .walking: return "Walking"
        case .stretching: return "Stretching"
        case .hydration: return "Hydration"
        case .nutrition: return "Nutrition"
        case .sleep: return "Sleep"
        case .rest: return "Rest"
        case .journaling: return "Journaling"
        case .socialConnection: return "Social Connection"
        case .outdoorTime: return "Outdoor Time"
        case .screenBreak: return "Screen Break"
        case .custom: return "Custom"
        }
    }
    
    var persianName: String {
        switch self {
        case .breathing: return "تمرین تنفسی"
        case .meditation: return "مدیتیشن"
        case .exercise: return "ورزش"
        case .walking: return "پیاده‌روی"
        case .stretching: return "کشش"
        case .hydration: return "نوشیدن آب"
        case .nutrition: return "تغذیه"
        case .sleep: return "خواب"
        case .rest: return "استراحت"
        case .journaling: return "نوشتن خاطرات"
        case .socialConnection: return "ارتباط اجتماعی"
        case .outdoorTime: return "فضای باز"
        case .screenBreak: return "استراحت از صفحه"
        case .custom: return "سفارشی"
        }
    }
    
    var icon: String {
        switch self {
        case .breathing: return "wind"
        case .meditation: return "brain.head.profile"
        case .exercise: return "figure.run"
        case .walking: return "figure.walk"
        case .stretching: return "figure.flexibility"
        case .hydration: return "drop.fill"
        case .nutrition: return "fork.knife"
        case .sleep: return "bed.double.fill"
        case .rest: return "powersleep"
        case .journaling: return "book.fill"
        case .socialConnection: return "person.2.fill"
        case .outdoorTime: return "sun.max.fill"
        case .screenBreak: return "eye.slash.fill"
        case .custom: return "star.fill"
        }
    }
    
    var color: String {
        switch self {
        case .breathing, .meditation: return "zeepPurple"
        case .exercise, .walking, .stretching: return "zeepSuccess"
        case .hydration, .nutrition: return "zeepInfo"
        case .sleep, .rest: return "zeepInfo"
        case .journaling, .socialConnection: return "zeepWarning"
        case .outdoorTime: return "zeepWarning"
        case .screenBreak: return "zeepSoftGrey"
        case .custom: return "zeepPurple"
        }
    }
}

// MARK: - Action Difficulty Enum

enum ActionDifficulty: String, Codable, CaseIterable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
    
    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
    
    var persianName: String {
        switch self {
        case .easy: return "آسان"
        case .medium: return "متوسط"
        case .hard: return "سخت"
        }
    }
    
    var icon: String {
        switch self {
        case .easy: return "1.circle.fill"
        case .medium: return "2.circle.fill"
        case .hard: return "3.circle.fill"
        }
    }
}

// MARK: - Action Priority Enum

enum ActionPriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .critical: return "Critical"
        }
    }
    
    var persianName: String {
        switch self {
        case .low: return "کم"
        case .medium: return "متوسط"
        case .high: return "بالا"
        case .critical: return "بحرانی"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "zeepSoftGrey"
        case .medium: return "zeepInfo"
        case .high: return "zeepWarning"
        case .critical: return "zeepError"
        }
    }
}

// MARK: - Mock Data

#if DEBUG
extension ActionPlan {
    /// Create a mock action plan for testing
    static func mock(userId: String = "test_user", date: Date = Date()) -> ActionPlan {
        let items = [
            ActionItem(
                title: "تمرین تنفس عمیق",
                description: "۵ دقیقه تنفس عمیق برای کاهش استرس",
                actionType: .breathing,
                scheduledTime: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: date),
                duration: 5,
                difficulty: .easy,
                priority: .high
            ),
            ActionItem(
                title: "پیاده‌روی ۱۵ دقیقه‌ای",
                description: "پیاده‌روی سبک در فضای باز",
                actionType: .walking,
                scheduledTime: Calendar.current.date(bySettingHour: 17, minute: 0, second: 0, of: date),
                duration: 15,
                difficulty: .easy,
                priority: .medium
            ),
            ActionItem(
                title: "خواب ۸ ساعته",
                description: "حداقل ۸ ساعت خواب با کیفیت",
                actionType: .sleep,
                scheduledTime: Calendar.current.date(bySettingHour: 23, minute: 0, second: 0, of: date),
                duration: 480,
                difficulty: .medium,
                priority: .high
            )
        ]
        
        return ActionPlan(
            userId: userId,
            date: date,
            title: "برنامه روزانه شما",
            planDescription: "برنامه شخصی‌سازی شده بر اساس داده‌های سلامتی شما",
            items: items
        )
    }
}
#endif
