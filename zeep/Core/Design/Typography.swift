//
//  Typography.swift
//  zeep
//
//  Design System - Typography
//  Implements SF Arabic font system with Persian RTL support
//

import SwiftUI

// MARK: - Typography System

extension Font {
    // MARK: - Display Fonts (Extra Large)
    
    /// Display Large - 34pt, Bold
    static let zeepDisplayLarge = Font.system(size: 34, weight: .bold, design: .default)
    
    /// Display Medium - 28pt, Bold
    static let zeepDisplayMedium = Font.system(size: 28, weight: .bold, design: .default)
    
    // MARK: - Headline Fonts
    
    /// Headline Large - 26pt, Semibold
    static let zeepHeadlineLarge = Font.system(size: 26, weight: .semibold, design: .default)
    
    /// Headline Medium - 22pt, Semibold
    static let zeepHeadlineMedium = Font.system(size: 22, weight: .semibold, design: .default)
    
    /// Headline Small - 18pt, Semibold
    static let zeepHeadlineSmall = Font.system(size: 18, weight: .semibold, design: .default)
    
    // MARK: - Body Fonts
    
    /// Body Large - 17pt, Regular
    static let zeepBodyLarge = Font.system(size: 17, weight: .regular, design: .default)
    
    /// Body Medium - 15pt, Regular
    static let zeepBodyMedium = Font.system(size: 15, weight: .regular, design: .default)
    
    /// Body Small - 13pt, Regular
    static let zeepBodySmall = Font.system(size: 13, weight: .regular, design: .default)
    
    // MARK: - Caption Fonts
    
    /// Caption Large - 13pt, Medium
    static let zeepCaptionLarge = Font.system(size: 13, weight: .medium, design: .default)
    
    /// Caption Medium - 12pt, Medium
    static let zeepCaptionMedium = Font.system(size: 12, weight: .medium, design: .default)
    
    /// Caption Small - 11pt, Medium
    static let zeepCaptionSmall = Font.system(size: 11, weight: .medium, design: .default)
    
    // MARK: - Footnote
    
    /// Footnote - 12pt, Regular
    static let zeepFootnote = Font.system(size: 12, weight: .regular, design: .default)
    
    // MARK: - Numeric Fonts (for metrics)
    
    /// Numeric Large - 32pt, Bold, Monospaced
    static let zeepNumericLarge = Font.system(size: 32, weight: .bold, design: .monospaced)
    
    /// Numeric Medium - 24pt, Semibold, Monospaced
    static let zeepNumericMedium = Font.system(size: 24, weight: .semibold, design: .monospaced)
    
    /// Numeric Small - 18pt, Medium, Monospaced
    static let zeepNumericSmall = Font.system(size: 18, weight: .medium, design: .monospaced)
}

// MARK: - Text Styles with Modifiers

struct ZeepTextStyle {
    // MARK: - Display Styles
    
    static func displayLarge(_ text: String) -> some View {
        Text(text)
            .font(.zeepDisplayLarge)
            .foregroundColor(.zeepWhite)
            .tracking(-0.5)
    }
    
    static func displayMedium(_ text: String) -> some View {
        Text(text)
            .font(.zeepDisplayMedium)
            .foregroundColor(.zeepWhite)
            .tracking(-0.3)
    }
    
    // MARK: - Headline Styles
    
    static func headlineLarge(_ text: String) -> some View {
        Text(text)
            .font(.zeepHeadlineLarge)
            .foregroundColor(.zeepWhite)
            .tracking(-0.2)
    }
    
    static func headlineMedium(_ text: String) -> some View {
        Text(text)
            .font(.zeepHeadlineMedium)
            .foregroundColor(.zeepWhite)
    }
    
    static func headlineSmall(_ text: String) -> some View {
        Text(text)
            .font(.zeepHeadlineSmall)
            .foregroundColor(.zeepWhite)
    }
    
    // MARK: - Body Styles
    
    static func bodyLarge(_ text: String) -> some View {
        Text(text)
            .font(.zeepBodyLarge)
            .foregroundColor(.zeepWhite)
            .lineSpacing(4)
    }
    
    static func bodyMedium(_ text: String) -> some View {
        Text(text)
            .font(.zeepBodyMedium)
            .foregroundColor(.zeepWhite)
            .lineSpacing(3)
    }
    
    static func bodySmall(_ text: String) -> some View {
        Text(text)
            .font(.zeepBodySmall)
            .foregroundColor(.zeepSoftGrey)
            .lineSpacing(2)
    }
    
    // MARK: - Caption Styles
    
    static func captionLarge(_ text: String) -> some View {
        Text(text)
            .font(.zeepCaptionLarge)
            .foregroundColor(.zeepSoftGrey)
    }
    
    static func captionMedium(_ text: String) -> some View {
        Text(text)
            .font(.zeepCaptionMedium)
            .foregroundColor(.zeepSoftGrey)
    }
    
    static func captionSmall(_ text: String) -> some View {
        Text(text)
            .font(.zeepCaptionSmall)
            .foregroundColor(.zeepSoftGrey)
            .opacity(0.8)
    }
    
    // MARK: - Numeric Styles
    
    static func numericLarge(_ value: String) -> some View {
        Text(value)
            .font(.zeepNumericLarge)
            .foregroundColor(.zeepWhite)
            .monospacedDigit()
    }
    
    static func numericMedium(_ value: String) -> some View {
        Text(value)
            .font(.zeepNumericMedium)
            .foregroundColor(.zeepWhite)
            .monospacedDigit()
    }
    
    static func numericSmall(_ value: String) -> some View {
        Text(value)
            .font(.zeepNumericSmall)
            .foregroundColor(.zeepSoftGrey)
            .monospacedDigit()
    }
}

// MARK: - View Modifiers for Typography

extension View {
    /// Apply Zeep display large style
    func zeepDisplayLarge() -> some View {
        self
            .font(.zeepDisplayLarge)
            .foregroundColor(.zeepWhite)
            .tracking(-0.5)
    }
    
    /// Apply Zeep headline style
    func zeepHeadline() -> some View {
        self
            .font(.zeepHeadlineLarge)
            .foregroundColor(.zeepWhite)
            .tracking(-0.2)
    }
    
    /// Apply Zeep body style
    func zeepBody() -> some View {
        self
            .font(.zeepBodyMedium)
            .foregroundColor(.zeepWhite)
            .lineSpacing(3)
    }
    
    /// Apply Zeep caption style
    func zeepCaption() -> some View {
        self
            .font(.zeepCaptionMedium)
            .foregroundColor(.zeepSoftGrey)
    }
    
    /// Apply Zeep numeric style
    func zeepNumeric() -> some View {
        self
            .font(.zeepNumericMedium)
            .foregroundColor(.zeepWhite)
            .monospacedDigit()
    }
}

// MARK: - Persian Number Formatter

struct PersianNumberFormatter {
    /// Convert Western numerals to Persian/Arabic-Indic numerals
    /// - Parameter number: Number to convert
    /// - Returns: String with Persian numerals
    static func toPersian(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "fa_IR")
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
    
    /// Convert Western numerals to Persian/Arabic-Indic numerals
    /// - Parameter number: Double to convert
    /// - Returns: String with Persian numerals
    static func toPersian(_ number: Double, decimals: Int = 1) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.minimumFractionDigits = decimals
        formatter.maximumFractionDigits = decimals
        return formatter.string(from: NSNumber(value: number)) ?? String(format: "%.\(decimals)f", number)
    }
    
    /// Convert string with Western numerals to Persian
    /// - Parameter text: Text containing numbers
    /// - Returns: Text with Persian numerals
    static func toPersian(_ text: String) -> String {
        let westernNumerals = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
        let persianNumerals = ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"]
        
        var result = text
        for (western, persian) in zip(westernNumerals, persianNumerals) {
            result = result.replacingOccurrences(of: western, with: persian)
        }
        return result
    }
}

// MARK: - Preview

#if DEBUG
struct TypographyPreview: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Display
                VStack(alignment: .leading, spacing: 8) {
                    Text("Display Styles")
                        .font(.zeepCaptionLarge)
                        .foregroundColor(.zeepSoftGrey)
                    
                    ZeepTextStyle.displayLarge("Display Large")
                    ZeepTextStyle.displayMedium("Display Medium")
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Headlines
                VStack(alignment: .leading, spacing: 8) {
                    Text("Headlines")
                        .font(.zeepCaptionLarge)
                        .foregroundColor(.zeepSoftGrey)
                    
                    ZeepTextStyle.headlineLarge("Headline Large")
                    ZeepTextStyle.headlineMedium("Headline Medium")
                    ZeepTextStyle.headlineSmall("Headline Small")
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Body
                VStack(alignment: .leading, spacing: 8) {
                    Text("Body Text")
                        .font(.zeepCaptionLarge)
                        .foregroundColor(.zeepSoftGrey)
                    
                    ZeepTextStyle.bodyLarge("Body Large - Regular weight for comfortable reading")
                    ZeepTextStyle.bodyMedium("Body Medium - Standard body text size")
                    ZeepTextStyle.bodySmall("Body Small - Smaller text for secondary information")
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Captions
                VStack(alignment: .leading, spacing: 8) {
                    Text("Captions")
                        .font(.zeepCaptionLarge)
                        .foregroundColor(.zeepSoftGrey)
                    
                    ZeepTextStyle.captionLarge("Caption Large")
                    ZeepTextStyle.captionMedium("Caption Medium")
                    ZeepTextStyle.captionSmall("Caption Small")
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Numeric
                VStack(alignment: .leading, spacing: 8) {
                    Text("Numeric Styles")
                        .font(.zeepCaptionLarge)
                        .foregroundColor(.zeepSoftGrey)
                    
                    ZeepTextStyle.numericLarge("72")
                    ZeepTextStyle.numericMedium("98.6")
                    ZeepTextStyle.numericSmall("12,345")
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Persian Numbers
                VStack(alignment: .leading, spacing: 8) {
                    Text("Persian Numbers")
                        .font(.zeepCaptionLarge)
                        .foregroundColor(.zeepSoftGrey)
                    
                    Text("Western: 1234567890")
                        .font(.zeepBodyMedium)
                        .foregroundColor(.zeepWhite)
                    
                    Text("Persian: \(PersianNumberFormatter.toPersian("1234567890"))")
                        .font(.zeepBodyMedium)
                        .foregroundColor(.zeepWhite)
                }
            }
            .padding()
        }
        .background(Color.zeepBlack)
    }
}

#Preview {
    TypographyPreview()
}
#endif
