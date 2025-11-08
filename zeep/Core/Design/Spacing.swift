//
//  Spacing.swift
//  zeep
//
//  Design System - Spacing & Layout
//  Defines consistent spacing values and layout utilities
//

import SwiftUI

// MARK: - Spacing System

struct ZeepSpacing {
    // MARK: - Base Spacing Values
    
    /// Extra small spacing - 4pt
    static let xs: CGFloat = 4
    
    /// Small spacing - 8pt
    static let sm: CGFloat = 8
    
    /// Medium spacing - 12pt
    static let md: CGFloat = 12
    
    /// Large spacing - 16pt
    static let lg: CGFloat = 16
    
    /// Extra large spacing - 24pt
    static let xl: CGFloat = 24
    
    /// 2X large spacing - 32pt
    static let xxl: CGFloat = 32
    
    /// 3X large spacing - 48pt
    static let xxxl: CGFloat = 48
    
    /// 4X large spacing - 64pt
    static let xxxxl: CGFloat = 64
    
    // MARK: - Semantic Spacing
    
    /// Standard padding for cards and containers
    static let cardPadding: CGFloat = 16
    
    /// Standard padding for screens
    static let screenPadding: CGFloat = 20
    
    /// Spacing between sections
    static let sectionSpacing: CGFloat = 24
    
    /// Spacing between list items
    static let listItemSpacing: CGFloat = 12
    
    /// Spacing for compact layouts
    static let compactSpacing: CGFloat = 8
}

// MARK: - Corner Radius System

struct ZeepRadius {
    /// Extra small radius - 4pt (for small elements)
    static let xs: CGFloat = 4
    
    /// Small radius - 8pt (for buttons, small cards)
    static let sm: CGFloat = 8
    
    /// Medium radius - 12pt (for standard cards)
    static let md: CGFloat = 12
    
    /// Large radius - 16pt (for large cards)
    static let lg: CGFloat = 16
    
    /// Extra large radius - 20pt (for prominent elements)
    static let xl: CGFloat = 20
    
    /// 2X large radius - 24pt (for hero elements)
    static let xxl: CGFloat = 24
    
    /// Circular radius - 999pt (for circular elements)
    static let circle: CGFloat = 999
    
    // MARK: - Semantic Radius
    
    /// Standard card corner radius
    static let card: CGFloat = 16
    
    /// Button corner radius
    static let button: CGFloat = 12
    
    /// Sheet corner radius
    static let sheet: CGFloat = 20
    
    /// Pill shape radius
    static let pill: CGFloat = 999
}

// MARK: - Shadow System

struct ZeepShadow {
    // MARK: - Shadow Definitions
    
    /// Small shadow for subtle depth
    static let small = Shadow(
        color: Color.zeepBlack.opacity(0.1),
        radius: 4,
        x: 0,
        y: 2
    )
    
    /// Medium shadow for cards
    static let medium = Shadow(
        color: Color.zeepBlack.opacity(0.15),
        radius: 8,
        x: 0,
        y: 4
    )
    
    /// Large shadow for elevated elements
    static let large = Shadow(
        color: Color.zeepBlack.opacity(0.2),
        radius: 16,
        x: 0,
        y: 8
    )
    
    /// Extra large shadow for modals
    static let xlarge = Shadow(
        color: Color.zeepBlack.opacity(0.25),
        radius: 24,
        x: 0,
        y: 12
    )
    
    /// Glow effect for purple accent
    static let purpleGlow = Shadow(
        color: Color.zeepPurple.opacity(0.3),
        radius: 12,
        x: 0,
        y: 0
    )
    
    /// Glass shadow for liquid glass effect
    static let glass = Shadow(
        color: Color.zeepBlack.opacity(0.2),
        radius: 20,
        x: 0,
        y: 10
    )
    
    struct Shadow {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - View Modifiers for Spacing

extension View {
    /// Apply standard card padding
    func cardPadding() -> some View {
        self.padding(ZeepSpacing.cardPadding)
    }
    
    /// Apply standard screen padding
    func screenPadding() -> some View {
        self.padding(ZeepSpacing.screenPadding)
    }
    
    /// Apply section spacing
    func sectionSpacing() -> some View {
        self.padding(.vertical, ZeepSpacing.sectionSpacing)
    }
}

// MARK: - View Modifiers for Shadows

extension View {
    /// Apply small shadow
    func shadowSmall() -> some View {
        let shadow = ZeepShadow.small
        return self.shadow(
            color: shadow.color,
            radius: shadow.radius,
            x: shadow.x,
            y: shadow.y
        )
    }
    
    /// Apply medium shadow
    func shadowMedium() -> some View {
        let shadow = ZeepShadow.medium
        return self.shadow(
            color: shadow.color,
            radius: shadow.radius,
            x: shadow.x,
            y: shadow.y
        )
    }
    
    /// Apply large shadow
    func shadowLarge() -> some View {
        let shadow = ZeepShadow.large
        return self.shadow(
            color: shadow.color,
            radius: shadow.radius,
            x: shadow.x,
            y: shadow.y
        )
    }
    
    /// Apply extra large shadow
    func shadowXLarge() -> some View {
        let shadow = ZeepShadow.xlarge
        return self.shadow(
            color: shadow.color,
            radius: shadow.radius,
            x: shadow.x,
            y: shadow.y
        )
    }
    
    /// Apply purple glow effect
    func purpleGlow() -> some View {
        let shadow = ZeepShadow.purpleGlow
        return self.shadow(
            color: shadow.color,
            radius: shadow.radius,
            x: shadow.x,
            y: shadow.y
        )
    }
    
    /// Apply glass shadow for liquid glass effect
    func glassShadow() -> some View {
        let shadow = ZeepShadow.glass
        return self.shadow(
            color: shadow.color,
            radius: shadow.radius,
            x: shadow.x,
            y: shadow.y
        )
    }
}

// MARK: - Layout Utilities

struct ZeepLayout {
    /// Standard screen width for calculations
    static let screenWidth = UIScreen.main.bounds.width
    
    /// Standard screen height for calculations
    static let screenHeight = UIScreen.main.bounds.height
    
    /// Safe area insets
    static var safeAreaInsets: UIEdgeInsets {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return .zero
        }
        return window.safeAreaInsets
    }
    
    /// Check if device is in compact width (iPhone portrait)
    static var isCompact: Bool {
        screenWidth < 400
    }
    
    /// Check if device is in regular width (iPad or iPhone landscape)
    static var isRegular: Bool {
        screenWidth >= 400
    }
}

// MARK: - Animation Presets

struct ZeepAnimation {
    /// Quick spring animation for micro-interactions
    static let quick = Animation.spring(response: 0.3, dampingFraction: 0.7)
    
    /// Standard spring animation for most UI transitions
    static let standard = Animation.spring(response: 0.4, dampingFraction: 0.75)
    
    /// Smooth spring animation for larger movements
    static let smooth = Animation.spring(response: 0.5, dampingFraction: 0.8)
    
    /// Bouncy spring animation for playful interactions
    static let bouncy = Animation.spring(response: 0.4, dampingFraction: 0.6)
    
    /// Gentle ease animation for subtle changes
    static let gentle = Animation.easeInOut(duration: 0.3)
    
    /// Liquid glass morphing animation
    static let liquidGlass = Animation.spring(response: 0.6, dampingFraction: 0.75, blendDuration: 0.3)
}

// MARK: - Haptic Feedback

struct ZeepHaptics {
    /// Light impact feedback
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Medium impact feedback
    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    /// Heavy impact feedback
    static func heavy() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    /// Success notification feedback
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    /// Warning notification feedback
    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
    
    /// Error notification feedback
    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
    
    /// Selection feedback
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

// MARK: - Preview

#if DEBUG
struct SpacingPreview: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ZeepSpacing.xl) {
                // Spacing values
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Spacing System")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    SpacingRow(label: "XS", value: ZeepSpacing.xs)
                    SpacingRow(label: "SM", value: ZeepSpacing.sm)
                    SpacingRow(label: "MD", value: ZeepSpacing.md)
                    SpacingRow(label: "LG", value: ZeepSpacing.lg)
                    SpacingRow(label: "XL", value: ZeepSpacing.xl)
                    SpacingRow(label: "XXL", value: ZeepSpacing.xxl)
                    SpacingRow(label: "XXXL", value: ZeepSpacing.xxxl)
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Corner radius
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Corner Radius")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    HStack(spacing: ZeepSpacing.md) {
                        RadiusBox(label: "XS", radius: ZeepRadius.xs)
                        RadiusBox(label: "SM", radius: ZeepRadius.sm)
                        RadiusBox(label: "MD", radius: ZeepRadius.md)
                        RadiusBox(label: "LG", radius: ZeepRadius.lg)
                    }
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Shadows
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Shadow System")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    HStack(spacing: ZeepSpacing.lg) {
                        ShadowBox(label: "Small")
                            .shadowSmall()
                        
                        ShadowBox(label: "Medium")
                            .shadowMedium()
                        
                        ShadowBox(label: "Large")
                            .shadowLarge()
                    }
                    
                    HStack(spacing: ZeepSpacing.lg) {
                        ShadowBox(label: "Purple Glow")
                            .purpleGlow()
                        
                        ShadowBox(label: "Glass")
                            .glassShadow()
                    }
                }
            }
            .padding(ZeepSpacing.screenPadding)
        }
        .background(Color.zeepBlack)
    }
}

struct SpacingRow: View {
    let label: String
    let value: CGFloat
    
    var body: some View {
        HStack {
            Text(label)
                .font(.zeepCaptionMedium)
                .foregroundColor(.zeepSoftGrey)
                .frame(width: 40, alignment: .leading)
            
            Rectangle()
                .fill(Color.zeepPurple)
                .frame(width: value, height: 20)
            
            Text("\(Int(value))pt")
                .font(.zeepCaptionSmall)
                .foregroundColor(.zeepSoftGrey)
        }
    }
}

struct RadiusBox: View {
    let label: String
    let radius: CGFloat
    
    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: radius)
                .fill(Color.zeepCharcoal)
                .frame(width: 60, height: 60)
                .overlay(
                    RoundedRectangle(cornerRadius: radius)
                        .stroke(Color.zeepPurple, lineWidth: 2)
                )
            
            Text(label)
                .font(.zeepCaptionSmall)
                .foregroundColor(.zeepSoftGrey)
        }
    }
}

struct ShadowBox: View {
    let label: String
    
    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: ZeepRadius.md)
                .fill(Color.zeepCharcoal)
                .frame(width: 80, height: 80)
            
            Text(label)
                .font(.zeepCaptionSmall)
                .foregroundColor(.zeepSoftGrey)
        }
    }
}

#Preview {
    SpacingPreview()
}
#endif
