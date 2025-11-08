//
//  Colors.swift
//  zeep
//
//  Design System - Color Palette
//  Implements Zeep's monochrome + purple accent scheme with iOS liquid glass effects
//

import SwiftUI

extension Color {
    // MARK: - Base Colors (Monochrome Palette)
    
    /// Primary background - Deep black #0B0B0C
    static let zeepBlack = Color(hex: "0B0B0C")
    
    /// Secondary background - Charcoal #1C1C1E
    static let zeepCharcoal = Color(hex: "1C1C1E")
    
    /// Tertiary background - Mid grey #2C2C2E
    static let zeepMidGrey = Color(hex: "2C2C2E")
    
    /// Text secondary - Soft grey #6E6E73
    static let zeepSoftGrey = Color(hex: "6E6E73")
    
    /// Text primary - Paper white #F6F6F7
    static let zeepWhite = Color(hex: "F6F6F7")
    
    // MARK: - Accent Color
    
    /// Primary accent - Purple #7A5AF8
    static let zeepPurple = Color(hex: "7A5AF8")
    
    /// Purple with reduced opacity for subtle effects
    static let zeepPurpleSubtle = Color(hex: "7A5AF8").opacity(0.15)
    
    /// Purple glow for liquid glass effects
    static let zeepPurpleGlow = Color(hex: "7A5AF8").opacity(0.3)
    
    // MARK: - Liquid Glass Effects
    
    /// Frosted glass background with blur
    static let glassBackground = Color.zeepCharcoal.opacity(0.7)
    
    /// Glass border with subtle shimmer
    static let glassBorder = Color.zeepWhite.opacity(0.1)
    
    /// Glass highlight for top edge
    static let glassHighlight = Color.zeepWhite.opacity(0.05)
    
    /// Glass shadow for depth
    static let glassShadow = Color.zeepBlack.opacity(0.3)
    
    // MARK: - Semantic Colors
    
    /// Success state - Green
    static let zeepSuccess = Color(hex: "34C759")
    
    /// Warning state - Orange
    static let zeepWarning = Color(hex: "FF9F0A")
    
    /// Error state - Red
    static let zeepError = Color(hex: "FF3B30")
    
    /// Info state - Blue
    static let zeepInfo = Color(hex: "007AFF")
    
    // MARK: - Gradient Definitions
    
    /// Background gradient (black to charcoal)
    static let backgroundGradient = LinearGradient(
        colors: [.zeepBlack, .zeepCharcoal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Card gradient with subtle depth
    static let cardGradient = LinearGradient(
        colors: [.zeepCharcoal, .zeepMidGrey],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Purple accent gradient
    static let purpleGradient = LinearGradient(
        colors: [
            Color(hex: "7A5AF8"),
            Color(hex: "9D7FF8")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Glass shimmer gradient for liquid effects
    static let glassShimmer = LinearGradient(
        colors: [
            Color.zeepWhite.opacity(0.0),
            Color.zeepWhite.opacity(0.05),
            Color.zeepWhite.opacity(0.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Hex Color Initializer

extension Color {
    /// Initialize Color from hex string
    /// - Parameter hex: Hex color string (e.g., "FF0000" or "#FF0000")
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Preview Helper

#if DEBUG
struct ColorsPreview: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Base colors
                ColorSection(title: "Base Colors") {
                    ColorSwatch(name: "Black", color: .zeepBlack)
                    ColorSwatch(name: "Charcoal", color: .zeepCharcoal)
                    ColorSwatch(name: "Mid Grey", color: .zeepMidGrey)
                    ColorSwatch(name: "Soft Grey", color: .zeepSoftGrey)
                    ColorSwatch(name: "White", color: .zeepWhite)
                }
                
                // Accent
                ColorSection(title: "Accent") {
                    ColorSwatch(name: "Purple", color: .zeepPurple)
                    ColorSwatch(name: "Purple Subtle", color: .zeepPurpleSubtle)
                }
                
                // Semantic
                ColorSection(title: "Semantic") {
                    ColorSwatch(name: "Success", color: .zeepSuccess)
                    ColorSwatch(name: "Warning", color: .zeepWarning)
                    ColorSwatch(name: "Error", color: .zeepError)
                    ColorSwatch(name: "Info", color: .zeepInfo)
                }
            }
            .padding()
        }
        .background(Color.zeepBlack)
    }
}

struct ColorSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.zeepWhite)
            
            content
        }
    }
}

struct ColorSwatch: View {
    let name: String
    let color: Color
    
    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 60, height: 60)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.zeepWhite.opacity(0.2), lineWidth: 1)
                )
            
            Text(name)
                .foregroundColor(.zeepWhite)
            
            Spacer()
        }
    }
}

#Preview {
    ColorsPreview()
}
#endif
