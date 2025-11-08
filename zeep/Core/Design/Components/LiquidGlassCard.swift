//
//  LiquidGlassCard.swift
//  zeep
//
//  Liquid Glass Card Component
//  Implements iOS liquid glass morphism effect with blur and shimmer
//

import SwiftUI

// MARK: - Liquid Glass Card

struct LiquidGlassCard<Content: View>: View {
    let content: Content
    let style: GlassStyle
    
    init(
        style: GlassStyle = .standard,
        @ViewBuilder content: () -> Content
    ) {
        self.style = style
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(style.padding)
            .background(
                ZStack {
                    // Base glass layer with blur
                    RoundedRectangle(cornerRadius: style.cornerRadius)
                        .fill(style.backgroundColor)
                        .background(
                            .ultraThinMaterial,
                            in: RoundedRectangle(cornerRadius: style.cornerRadius)
                        )
                    
                    // Shimmer gradient overlay
                    RoundedRectangle(cornerRadius: style.cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.zeepWhite.opacity(0),
                                    Color.zeepWhite.opacity(0.03),
                                    Color.zeepWhite.opacity(0)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Top highlight for depth
                    RoundedRectangle(cornerRadius: style.cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.zeepWhite.opacity(0.15),
                                    Color.zeepWhite.opacity(0.05),
                                    Color.zeepWhite.opacity(0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                }
            )
            .shadow(
                color: style.shadowColor,
                radius: style.shadowRadius,
                x: 0,
                y: style.shadowY
            )
    }
}

// MARK: - Glass Styles

extension LiquidGlassCard {
    enum GlassStyle {
        case standard
        case prominent
        case subtle
        case purple
        case compact
        
        var backgroundColor: Color {
            switch self {
            case .standard:
                return Color.zeepCharcoal.opacity(0.6)
            case .prominent:
                return Color.zeepCharcoal.opacity(0.7)
            case .subtle:
                return Color.zeepCharcoal.opacity(0.4)
            case .purple:
                return Color.zeepPurple.opacity(0.15)
            case .compact:
                return Color.zeepCharcoal.opacity(0.5)
            }
        }
        
        var cornerRadius: CGFloat {
            switch self {
            case .standard:
                return ZeepRadius.card
            case .prominent:
                return ZeepRadius.xl
            case .subtle:
                return ZeepRadius.md
            case .purple:
                return ZeepRadius.lg
            case .compact:
                return ZeepRadius.sm
            }
        }
        
        var padding: CGFloat {
            switch self {
            case .standard, .prominent, .purple:
                return ZeepSpacing.cardPadding
            case .subtle:
                return ZeepSpacing.md
            case .compact:
                return ZeepSpacing.sm
            }
        }
        
        var shadowColor: Color {
            switch self {
            case .purple:
                return Color.zeepPurple.opacity(0.3)
            default:
                return Color.zeepBlack.opacity(0.2)
            }
        }
        
        var shadowRadius: CGFloat {
            switch self {
            case .prominent:
                return 20
            case .standard, .purple:
                return 15
            case .subtle, .compact:
                return 10
            }
        }
        
        var shadowY: CGFloat {
            switch self {
            case .prominent:
                return 10
            case .standard, .purple:
                return 8
            case .subtle, .compact:
                return 5
            }
        }
    }
}

// MARK: - Animated Glass Card (with press effect)

struct AnimatedGlassCard<Content: View>: View {
    let content: Content
    let style: LiquidGlassCard<Content>.GlassStyle
    let action: () -> Void
    
    @State private var isPressed = false
    
    init(
        style: LiquidGlassCard<Content>.GlassStyle = .standard,
        action: @escaping () -> Void = {},
        @ViewBuilder content: () -> Content
    ) {
        self.style = style
        self.action = action
        self.content = content()
    }
    
    var body: some View {
        Button(action: {
            ZeepHaptics.light()
            action()
        }) {
            LiquidGlassCard(style: style) {
                content
            }
        }
        .buttonStyle(GlassButtonStyle(isPressed: $isPressed))
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(ZeepAnimation.quick, value: isPressed)
    }
}

// MARK: - Glass Button Style

struct GlassButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}

// MARK: - Health Metric Glass Card

struct HealthMetricGlassCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let trend: TrendDirection?
    let color: Color
    
    init(
        icon: String,
        title: String,
        value: String,
        unit: String,
        trend: TrendDirection? = nil,
        color: Color = .zeepPurple
    ) {
        self.icon = icon
        self.title = title
        self.value = value
        self.unit = unit
        self.trend = trend
        self.color = color
    }
    
    var body: some View {
        LiquidGlassCard(style: .standard) {
            VStack(alignment: .leading, spacing: ZeepSpacing.sm) {
                // Header with icon and trend
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(color)
                    
                    Spacer()
                    
                    if let trend = trend {
                        TrendIndicator(direction: trend)
                    }
                }
                
                Spacer()
                
                // Title
                Text(title)
                    .font(.zeepCaptionLarge)
                    .foregroundColor(.zeepSoftGrey)
                
                // Value
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(.zeepNumericLarge)
                        .foregroundColor(.zeepWhite)
                    
                    Text(unit)
                        .font(.zeepBodySmall)
                        .foregroundColor(.zeepSoftGrey)
                }
            }
            .frame(height: 120)
        }
    }
    
    enum TrendDirection {
        case up
        case down
        case stable
        
        var icon: String {
            switch self {
            case .up: return "arrow.up.right"
            case .down: return "arrow.down.right"
            case .stable: return "arrow.right"
            }
        }
        
        var color: Color {
            switch self {
            case .up: return .zeepSuccess
            case .down: return .zeepError
            case .stable: return .zeepSoftGrey
            }
        }
    }
}

// MARK: - Trend Indicator

struct TrendIndicator: View {
    let direction: HealthMetricGlassCard.TrendDirection
    
    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: direction.icon)
                .font(.system(size: 12, weight: .semibold))
            
            Text(directionText)
                .font(.zeepCaptionSmall)
        }
        .foregroundColor(direction.color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(direction.color.opacity(0.15))
        )
    }
    
    var directionText: String {
        switch direction {
        case .up: return "بالا"
        case .down: return "پایین"
        case .stable: return "ثابت"
        }
    }
}

// MARK: - Nudge Banner Glass Card

struct NudgeBannerGlassCard: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void
    
    var body: some View {
        AnimatedGlassCard(style: .purple, action: action) {
            HStack(spacing: ZeepSpacing.md) {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color.zeepPurple.opacity(0.2))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.zeepPurple)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.zeepHeadlineSmall)
                        .foregroundColor(.zeepWhite)
                    
                    Text(message)
                        .font(.zeepBodySmall)
                        .foregroundColor(.zeepSoftGrey)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Action indicator
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.zeepPurple)
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct LiquidGlassCardPreview: View {
    var body: some View {
        ScrollView {
            VStack(spacing: ZeepSpacing.xl) {
                // Standard glass cards
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Glass Card Styles")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    LiquidGlassCard(style: .standard) {
                        Text("Standard Glass Card")
                            .font(.zeepBodyMedium)
                            .foregroundColor(.zeepWhite)
                    }
                    
                    LiquidGlassCard(style: .prominent) {
                        Text("Prominent Glass Card")
                            .font(.zeepBodyMedium)
                            .foregroundColor(.zeepWhite)
                    }
                    
                    LiquidGlassCard(style: .subtle) {
                        Text("Subtle Glass Card")
                            .font(.zeepBodyMedium)
                            .foregroundColor(.zeepWhite)
                    }
                    
                    LiquidGlassCard(style: .purple) {
                        Text("Purple Glass Card")
                            .font(.zeepBodyMedium)
                            .foregroundColor(.zeepWhite)
                    }
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Health metric cards
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Health Metric Cards")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    HStack(spacing: ZeepSpacing.md) {
                        HealthMetricGlassCard(
                            icon: "heart.fill",
                            title: "ضربان قلب",
                            value: "72",
                            unit: "BPM",
                            trend: .stable,
                            color: .zeepError
                        )
                        
                        HealthMetricGlassCard(
                            icon: "figure.walk",
                            title: "قدم‌ها",
                            value: "8.5K",
                            unit: "قدم",
                            trend: .up,
                            color: .zeepSuccess
                        )
                    }
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Nudge banner
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Nudge Banner")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    NudgeBannerGlassCard(
                        icon: "wind",
                        title: "تمرین تنفس",
                        message: "۲ دقیقه تنفس عمیق برای کاهش استرس",
                        actionTitle: "شروع",
                        action: {}
                    )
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
    }
}

#Preview {
    LiquidGlassCardPreview()
}
#endif
