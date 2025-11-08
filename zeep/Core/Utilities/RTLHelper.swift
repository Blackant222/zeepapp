//
//  RTLHelper.swift
//  zeep
//
//  RTL (Right-to-Left) Support Utilities
//  Handles Persian/Arabic layout direction and mirroring
//

import SwiftUI

// MARK: - RTL Helper

struct RTLHelper {
    /// Current layout direction based on locale
    static var isRTL: Bool {
        return Locale.current.language.languageCode?.identifier == "fa" ||
               Locale.current.language.languageCode?.identifier == "ar"
    }
    
    /// Get appropriate layout direction
    static var layoutDirection: LayoutDirection {
        return isRTL ? .rightToLeft : .leftToRight
    }
    
    /// Mirror horizontal alignment for RTL
    static func alignment(_ alignment: HorizontalAlignment) -> HorizontalAlignment {
        guard isRTL else { return alignment }
        
        switch alignment {
        case .leading:
            return .trailing
        case .trailing:
            return .leading
        default:
            return alignment
        }
    }
    
    /// Mirror text alignment for RTL
    static func textAlignment(_ alignment: TextAlignment) -> TextAlignment {
        guard isRTL else { return alignment }
        
        switch alignment {
        case .leading:
            return .trailing
        case .trailing:
            return .leading
        default:
            return alignment
        }
    }
    
    /// Mirror edge for RTL
    static func edge(_ edge: Edge) -> Edge {
        guard isRTL else { return edge }
        
        switch edge {
        case .leading:
            return .trailing
        case .trailing:
            return .leading
        default:
            return edge
        }
    }
    
    /// Get chevron icon based on direction
    static func chevronIcon(direction: ChevronDirection) -> String {
        let isReversed = isRTL
        
        switch direction {
        case .forward:
            return isReversed ? "chevron.left" : "chevron.right"
        case .backward:
            return isReversed ? "chevron.right" : "chevron.left"
        case .up:
            return "chevron.up"
        case .down:
            return "chevron.down"
        }
    }
    
    enum ChevronDirection {
        case forward
        case backward
        case up
        case down
    }
}

// MARK: - RTL View Modifiers

extension View {
    /// Apply RTL-aware layout direction
    func rtlLayout() -> some View {
        self.environment(\.layoutDirection, RTLHelper.layoutDirection)
    }
    
    /// Mirror view horizontally for RTL
    func rtlMirrored() -> some View {
        self.scaleEffect(x: RTLHelper.isRTL ? -1 : 1, y: 1)
    }
    
    /// Apply RTL-aware padding
    func rtlPadding(leading: CGFloat = 0, trailing: CGFloat = 0) -> some View {
        self.padding(
            .leading,
            RTLHelper.isRTL ? trailing : leading
        )
        .padding(
            .trailing,
            RTLHelper.isRTL ? leading : trailing
        )
    }
}

// MARK: - RTL Container

struct RTLContainer<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .environment(\.layoutDirection, RTLHelper.layoutDirection)
    }
}

// MARK: - Persian Date Formatter

struct PersianDateFormatter {
    /// Format date to Persian calendar
    static func format(_ date: Date, style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .persian)
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.dateStyle = style
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    /// Format date with time to Persian
    static func formatWithTime(_ date: Date, dateStyle: DateFormatter.Style = .medium, timeStyle: DateFormatter.Style = .short) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .persian)
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.dateStyle = dateStyle
        formatter.timeStyle = timeStyle
        return formatter.string(from: date)
    }
    
    /// Get Persian day name
    static func dayName(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .persian)
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
    
    /// Get Persian month name
    static func monthName(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .persian)
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    
    /// Get relative time string in Persian
    static func relativeTime(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Persian Text Utilities

struct PersianTextHelper {
    /// Common Persian health terms
    static let healthTerms: [String: String] = [
        "heart_rate": "ضربان قلب",
        "hrv": "تنوع ضربان قلب",
        "steps": "قدم‌ها",
        "sleep": "خواب",
        "stress": "استرس",
        "recovery": "بازیابی",
        "workout": "تمرین",
        "calories": "کالری",
        "distance": "مسافت",
        "active_energy": "انرژی فعال",
        "resting_heart_rate": "ضربان قلب استراحت",
        "blood_pressure": "فشار خون",
        "oxygen_saturation": "اشباع اکسیژن",
        "body_temperature": "دمای بدن",
        "respiratory_rate": "تعداد تنفس",
        "cycle": "چرخه",
        "ovulation": "تخمک‌گذاری",
        "period": "پریود",
        "fertility": "باروری"
    ]
    
    /// Get Persian translation for health term
    static func translate(_ key: String) -> String {
        return healthTerms[key] ?? key
    }
    
    /// Format health metric with Persian unit
    static func formatMetric(value: Double, unit: HealthUnit) -> String {
        let numberString = PersianNumberFormatter.toPersian(value, decimals: unit.decimals)
        return "\(numberString) \(unit.persianName)"
    }
    
    enum HealthUnit {
        case bpm
        case steps
        case hours
        case minutes
        case calories
        case kilometers
        case meters
        case percentage
        case celsius
        case mmHg
        
        var persianName: String {
            switch self {
            case .bpm: return "ضربه در دقیقه"
            case .steps: return "قدم"
            case .hours: return "ساعت"
            case .minutes: return "دقیقه"
            case .calories: return "کالری"
            case .kilometers: return "کیلومتر"
            case .meters: return "متر"
            case .percentage: return "درصد"
            case .celsius: return "درجه"
            case .mmHg: return "میلی‌متر جیوه"
            }
        }
        
        var decimals: Int {
            switch self {
            case .bpm, .steps, .calories, .minutes:
                return 0
            case .hours, .kilometers, .percentage:
                return 1
            case .meters, .celsius, .mmHg:
                return 0
            }
        }
    }
}

// MARK: - Locale Manager

class LocaleManager: ObservableObject {
    @Published var currentLocale: Locale = Locale.current
    @Published var usePersianNumerals: Bool = true
    
    static let shared = LocaleManager()
    
    private init() {
        // Load saved preferences
        if let savedLocaleIdentifier = UserDefaults.standard.string(forKey: "app_locale") {
            currentLocale = Locale(identifier: savedLocaleIdentifier)
        }
        usePersianNumerals = UserDefaults.standard.bool(forKey: "use_persian_numerals")
    }
    
    /// Switch to Persian locale
    func switchToPersian() {
        currentLocale = Locale(identifier: "fa_IR")
        UserDefaults.standard.set("fa_IR", forKey: "app_locale")
        objectWillChange.send()
    }
    
    /// Switch to English locale
    func switchToEnglish() {
        currentLocale = Locale(identifier: "en_US")
        UserDefaults.standard.set("en_US", forKey: "app_locale")
        objectWillChange.send()
    }
    
    /// Toggle Persian numerals
    func togglePersianNumerals() {
        usePersianNumerals.toggle()
        UserDefaults.standard.set(usePersianNumerals, forKey: "use_persian_numerals")
    }
    
    /// Check if current locale is RTL
    var isRTL: Bool {
        return currentLocale.language.languageCode?.identifier == "fa" ||
               currentLocale.language.languageCode?.identifier == "ar"
    }
}

// MARK: - Preview

#if DEBUG
struct RTLHelperPreview: View {
    @StateObject private var localeManager = LocaleManager.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ZeepSpacing.xl) {
                // RTL Status
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("RTL Status")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    LiquidGlassCard(style: .standard) {
                        VStack(alignment: .leading, spacing: ZeepSpacing.sm) {
                            HStack {
                                Text("Is RTL:")
                                    .foregroundColor(.zeepSoftGrey)
                                Spacer()
                                Text(RTLHelper.isRTL ? "Yes" : "No")
                                    .foregroundColor(.zeepWhite)
                            }
                            
                            HStack {
                                Text("Layout Direction:")
                                    .foregroundColor(.zeepSoftGrey)
                                Spacer()
                                Text(RTLHelper.layoutDirection == .rightToLeft ? "RTL" : "LTR")
                                    .foregroundColor(.zeepWhite)
                            }
                        }
                    }
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Chevron Icons
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Chevron Icons (RTL-aware)")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    HStack(spacing: ZeepSpacing.lg) {
                        VStack {
                            Image(systemName: RTLHelper.chevronIcon(direction: .forward))
                                .font(.system(size: 24))
                                .foregroundColor(.zeepPurple)
                            Text("Forward")
                                .font(.zeepCaptionSmall)
                                .foregroundColor(.zeepSoftGrey)
                        }
                        
                        VStack {
                            Image(systemName: RTLHelper.chevronIcon(direction: .backward))
                                .font(.system(size: 24))
                                .foregroundColor(.zeepPurple)
                            Text("Backward")
                                .font(.zeepCaptionSmall)
                                .foregroundColor(.zeepSoftGrey)
                        }
                    }
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Persian Date
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Persian Date Formatting")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    LiquidGlassCard(style: .standard) {
                        VStack(alignment: .leading, spacing: ZeepSpacing.sm) {
                            Text("Today:")
                                .font(.zeepCaptionMedium)
                                .foregroundColor(.zeepSoftGrey)
                            
                            Text(PersianDateFormatter.format(Date()))
                                .font(.zeepBodyLarge)
                                .foregroundColor(.zeepWhite)
                            
                            Text(PersianDateFormatter.dayName(Date()))
                                .font(.zeepBodyMedium)
                                .foregroundColor(.zeepPurple)
                        }
                    }
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Health Terms
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Persian Health Terms")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    LiquidGlassCard(style: .standard) {
                        VStack(alignment: .leading, spacing: ZeepSpacing.sm) {
                            TermRow(english: "Heart Rate", persian: PersianTextHelper.translate("heart_rate"))
                            TermRow(english: "HRV", persian: PersianTextHelper.translate("hrv"))
                            TermRow(english: "Steps", persian: PersianTextHelper.translate("steps"))
                            TermRow(english: "Sleep", persian: PersianTextHelper.translate("sleep"))
                            TermRow(english: "Stress", persian: PersianTextHelper.translate("stress"))
                        }
                    }
                }
            }
            .padding(ZeepSpacing.screenPadding)
        }
        .background(
            LinearGradient(
                colors: [Color.zeepBlack, Color.zeepCharcoal],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .rtlLayout()
    }
}

struct TermRow: View {
    let english: String
    let persian: String
    
    var body: some View {
        HStack {
            Text(english)
                .font(.zeepBodySmall)
                .foregroundColor(.zeepSoftGrey)
            
            Spacer()
            
            Text(persian)
                .font(.zeepBodyMedium)
                .foregroundColor(.zeepWhite)
        }
    }
}

#Preview {
    RTLHelperPreview()
}
#endif
