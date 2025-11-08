//
//  ZeepButton.swift
//  zeep
//
//  Button Component with Liquid Glass Effects
//  Implements various button styles with haptic feedback
//

import SwiftUI

// MARK: - Zeep Button

struct ZeepButton: View {
    let title: String
    let icon: String?
    let style: ButtonStyle
    let size: ButtonSize
    let isLoading: Bool
    let isDisabled: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    init(
        _ title: String,
        icon: String? = nil,
        style: ButtonStyle = .primary,
        size: ButtonSize = .medium,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.size = size
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            guard !isDisabled && !isLoading else { return }
            ZeepHaptics.medium()
            action()
        }) {
            HStack(spacing: size.iconSpacing) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: style.foregroundColor))
                        .scaleEffect(0.8)
                } else if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: size.iconSize, weight: .semibold))
                }
                
                Text(title)
                    .font(size.font)
                    .fontWeight(.semibold)
            }
            .foregroundColor(style.foregroundColor)
            .frame(maxWidth: size.isFullWidth ? .infinity : nil)
            .frame(height: size.height)
            .padding(.horizontal, size.horizontalPadding)
            .background(
                ZStack {
                    // Base background
                    RoundedRectangle(cornerRadius: size.cornerRadius)
                        .fill(style.backgroundColor)
                    
                    // Glass effect for glass style
                    if style == .glass {
                        RoundedRectangle(cornerRadius: size.cornerRadius)
                            .fill(.ultraThinMaterial)
                    }
                    
                    // Gradient overlay for primary
                    if style == .primary {
                        RoundedRectangle(cornerRadius: size.cornerRadius)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.zeepWhite.opacity(0.1),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                    
                    // Border for outlined style
                    if style == .outlined {
                        RoundedRectangle(cornerRadius: size.cornerRadius)
                            .strokeBorder(style.borderColor, lineWidth: 1.5)
                    }
                }
            )
            .opacity(isDisabled ? 0.5 : 1.0)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(ZeepAnimation.quick, value: isPressed)
        }
        .buttonStyle(PressableButtonStyle(isPressed: $isPressed))
        .disabled(isDisabled || isLoading)
    }
}

// MARK: - Button Styles

extension ZeepButton {
    enum ButtonStyle {
        case primary
        case secondary
        case outlined
        case ghost
        case glass
        case destructive
        
        var backgroundColor: Color {
            switch self {
            case .primary:
                return .zeepPurple
            case .secondary:
                return .zeepCharcoal
            case .outlined, .ghost:
                return .clear
            case .glass:
                return Color.zeepCharcoal.opacity(0.5)
            case .destructive:
                return .zeepError
            }
        }
        
        var foregroundColor: Color {
            switch self {
            case .primary, .destructive:
                return .zeepWhite
            case .secondary, .glass:
                return .zeepWhite
            case .outlined, .ghost:
                return .zeepPurple
            }
        }
        
        var borderColor: Color {
            switch self {
            case .outlined:
                return .zeepPurple
            default:
                return .clear
            }
        }
    }
}

// MARK: - Button Sizes

extension ZeepButton {
    enum ButtonSize {
        case small
        case medium
        case large
        case extraLarge
        
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 48
            case .large: return 56
            case .extraLarge: return 64
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 16
            case .medium: return 20
            case .large: return 24
            case .extraLarge: return 28
            }
        }
        
        var cornerRadius: CGFloat {
            switch self {
            case .small: return ZeepRadius.sm
            case .medium: return ZeepRadius.button
            case .large: return ZeepRadius.lg
            case .extraLarge: return ZeepRadius.xl
            }
        }
        
        var font: Font {
            switch self {
            case .small: return .zeepBodySmall
            case .medium: return .zeepBodyMedium
            case .large: return .zeepBodyLarge
            case .extraLarge: return .zeepHeadlineSmall
            }
        }
        
        var iconSize: CGFloat {
            switch self {
            case .small: return 14
            case .medium: return 16
            case .large: return 18
            case .extraLarge: return 20
            }
        }
        
        var iconSpacing: CGFloat {
            switch self {
            case .small: return 6
            case .medium: return 8
            case .large: return 10
            case .extraLarge: return 12
            }
        }
        
        var isFullWidth: Bool {
            switch self {
            case .large, .extraLarge: return true
            default: return false
            }
        }
    }
}

// MARK: - Pressable Button Style

struct PressableButtonStyle: SwiftUI.ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}

// MARK: - Icon Button (Circular)

struct ZeepIconButton: View {
    let icon: String
    let style: IconButtonStyle
    let size: IconButtonSize
    let action: () -> Void
    
    @State private var isPressed = false
    
    init(
        icon: String,
        style: IconButtonStyle = .primary,
        size: IconButtonSize = .medium,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.style = style
        self.size = size
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            ZeepHaptics.light()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: size.iconSize, weight: .semibold))
                .foregroundColor(style.foregroundColor)
                .frame(width: size.dimension, height: size.dimension)
                .background(
                    ZStack {
                        Circle()
                            .fill(style.backgroundColor)
                        
                        if style == .glass {
                            Circle()
                                .fill(.ultraThinMaterial)
                        }
                        
                        if style == .outlined {
                            Circle()
                                .strokeBorder(style.borderColor, lineWidth: 1.5)
                        }
                    }
                )
                .scaleEffect(isPressed ? 0.9 : 1.0)
                .animation(ZeepAnimation.quick, value: isPressed)
        }
        .buttonStyle(PressableButtonStyle(isPressed: $isPressed))
    }
    
    enum IconButtonStyle {
        case primary
        case secondary
        case outlined
        case glass
        case ghost
        
        var backgroundColor: Color {
            switch self {
            case .primary:
                return .zeepPurple
            case .secondary:
                return .zeepCharcoal
            case .outlined, .ghost:
                return .clear
            case .glass:
                return Color.zeepCharcoal.opacity(0.5)
            }
        }
        
        var foregroundColor: Color {
            switch self {
            case .primary:
                return .zeepWhite
            case .secondary, .glass:
                return .zeepWhite
            case .outlined, .ghost:
                return .zeepPurple
            }
        }
        
        var borderColor: Color {
            switch self {
            case .outlined:
                return .zeepPurple
            default:
                return .clear
            }
        }
    }
    
    enum IconButtonSize {
        case small
        case medium
        case large
        
        var dimension: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 44
            case .large: return 56
            }
        }
        
        var iconSize: CGFloat {
            switch self {
            case .small: return 16
            case .medium: return 20
            case .large: return 24
            }
        }
    }
}

// MARK: - Floating Action Button

struct ZeepFloatingButton: View {
    let icon: String
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            ZeepHaptics.medium()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.zeepWhite)
                .frame(width: 64, height: 64)
                .background(
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.zeepPurple,
                                        Color.zeepPurple.opacity(0.8)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.zeepWhite.opacity(0.2),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                )
                .shadow(
                    color: Color.zeepPurple.opacity(0.4),
                    radius: 20,
                    x: 0,
                    y: 10
                )
                .scaleEffect(isPressed ? 0.92 : 1.0)
                .animation(ZeepAnimation.bouncy, value: isPressed)
        }
        .buttonStyle(PressableButtonStyle(isPressed: $isPressed))
    }
}

// MARK: - Preview

#if DEBUG
struct ZeepButtonPreview: View {
    @State private var isLoading = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: ZeepSpacing.xl) {
                // Button styles
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Button Styles")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    ZeepButton("Primary Button", icon: "checkmark", style: .primary) {}
                    ZeepButton("Secondary Button", icon: "star.fill", style: .secondary) {}
                    ZeepButton("Outlined Button", icon: "heart", style: .outlined) {}
                    ZeepButton("Ghost Button", style: .ghost) {}
                    ZeepButton("Glass Button", icon: "sparkles", style: .glass) {}
                    ZeepButton("Destructive Button", icon: "trash", style: .destructive) {}
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Button sizes
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Button Sizes")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    ZeepButton("Small", size: .small) {}
                    ZeepButton("Medium", size: .medium) {}
                    ZeepButton("Large", size: .large) {}
                    ZeepButton("Extra Large", size: .extraLarge) {}
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Button states
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Button States")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    ZeepButton("Loading", isLoading: true) {}
                    ZeepButton("Disabled", isDisabled: true) {}
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Icon buttons
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Icon Buttons")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    HStack(spacing: ZeepSpacing.md) {
                        ZeepIconButton(icon: "heart.fill", style: .primary) {}
                        ZeepIconButton(icon: "star.fill", style: .secondary) {}
                        ZeepIconButton(icon: "bell.fill", style: .outlined) {}
                        ZeepIconButton(icon: "gear", style: .glass) {}
                        ZeepIconButton(icon: "plus", style: .ghost) {}
                    }
                    
                    HStack(spacing: ZeepSpacing.md) {
                        ZeepIconButton(icon: "heart.fill", size: .small) {}
                        ZeepIconButton(icon: "heart.fill", size: .medium) {}
                        ZeepIconButton(icon: "heart.fill", size: .large) {}
                    }
                }
                
                Divider().background(Color.zeepSoftGrey.opacity(0.3))
                
                // Floating button
                VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                    Text("Floating Action Button")
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    HStack {
                        Spacer()
                        ZeepFloatingButton(icon: "plus") {}
                        Spacer()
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
    }
}

#Preview {
    ZeepButtonPreview()
}
#endif
