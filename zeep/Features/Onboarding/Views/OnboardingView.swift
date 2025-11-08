//
//  OnboardingView.swift
//  zeep
//
//  Onboarding Flow
//  Welcome screen and phone verification
//

import SwiftUI

// MARK: - Onboarding View

struct OnboardingView: View {
    // MARK: - Properties
    
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authViewModel = AuthService()
    @State private var currentStep: OnboardingStep = .welcome
    @State private var phoneNumber = ""
    @State private var verificationCode = ""
    @State private var showError = false
    @State private var errorMessage = ""
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.zeepBlack, Color.zeepCharcoal],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerSection
                    
                    // Content based on current step
                    switch currentStep {
                    case .welcome:
                        welcomeContent
                    case .phoneVerification:
                        phoneVerificationContent
                    case .codeVerification:
                        codeVerificationContent
                    case .profileSetup:
                        profileSetupContent
                    case .complete:
                        completeContent
                    }
                }
                .padding(.horizontal, ZeepSpacing.screenPadding)
                .padding(.bottom, ZeepSpacing.xxxl)
            }
            .navigationBarHidden(true)
            .alert("خطا", isPresented: $showError) {
                Button("متوجه شدم", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
        .onReceive(authViewModel.$error) { error in
            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
                authViewModel.error = nil
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            if currentStep != .welcome {
                Button(action: {
                    withAnimation(.easeInOut) {
                        currentStep = currentStep.previous()
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.zeepPurple)
                }
            }
            
            Spacer()
            
            if currentStep != .complete {
                Text(currentStep.title)
                    .font(.zeepHeadlineMedium)
                    .foregroundColor(.zeepWhite)
            }
        }
        .padding(.top, ZeepSpacing.xl)
        .padding(.bottom, ZeepSpacing.lg)
    }
    
    // MARK: - Welcome Content
    
    private var welcomeContent: some View {
        VStack(spacing: ZeepSpacing.xl) {
            // Logo and title
            VStack(spacing: ZeepSpacing.lg) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.zeepPurple)
                    .shadow(color: .zeepPurple.opacity(0.3), radius: 20, x: 0, y: 0)
                
                Text("به زیپ خوش آمدید")
                    .font(.zeepDisplayLarge)
                    .foregroundColor(.zeepWhite)
                
                Text("همراه هوشمند شما برای سلامتی و تندرستی")
                    .font(.zeepBodyMedium)
                    .foregroundColor(.zeepSoftGrey)
                    .multilineTextAlignment(.center)
            }
            
            // Features
            VStack(spacing: ZeepSpacing.md) {
                featureRow(
                    icon: "heart.fill",
                    title: "پایش سلامتی",
                    description: "ضربان قلب، خواب و فعالیت روزانه"
                )
                
                featureRow(
                    icon: "brain.head.profile",
                    title: "بینش‌های هوشمند",
                    description: "تحلیل داده‌ها و ارائه توصیه‌های شخصی"
                )
                
                featureRow(
                    icon: "checkmark.circle.fill",
                    title: "برنامه روزانه",
                    description: "اهداف واقع‌بینانه و قابل دستیابی"
                )
            }
            
            Spacer()
            
            // Continue button
            ZeepButton(
                title: "شروع",
                style: .primary,
                size: .large
            ) {
                withAnimation(.easeInOut) {
                    currentStep = .phoneVerification
                }
            }
            .padding(.bottom, ZeepSpacing.xl)
        }
    }
    
    // MARK: - Phone Verification Content
    
    private var phoneVerificationContent: some View {
        VStack(spacing: ZeepSpacing.xl) {
            // Icon and title
            VStack(spacing: ZeepSpacing.md) {
                Image(systemName: "phone.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.zeepPurple)
                
                Text("شماره تلفن خود را وارد کنید")
                    .font(.zeepHeadlineMedium)
                    .foregroundColor(.zeepWhite)
                
                Text("کد تایید به این شماره ارسال خواهد شد")
                    .font(.zeepBodySmall)
                    .foregroundColor(.zeepSoftGrey)
            }
            
            // Phone number input
            VStack(spacing: ZeepSpacing.md) {
                TextField("09123456789", text: $phoneNumber)
                    .keyboardType(.phonePad)
                    .font(.zeepBodyLarge)
                    .foregroundColor(.zeepWhite)
                    .padding(.horizontal, ZeepSpacing.md)
                    .padding(.vertical, ZeepSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: ZeepRadius.md)
                            .fill(Color.zeepCharcoal.opacity(0.5))
                            .overlay(
                                RoundedRectangle(cornerRadius: ZeepRadius.md)
                                    .stroke(Color.zeepSoftGrey.opacity(0.3), lineWidth: 1)
                            )
                    )
                
                Text("شماره موبایل ۱۱ رقمی")
                    .font(.zeepCaptionSmall)
                    .foregroundColor(.zeepSoftGrey)
            }
            
            Spacer()
            
            // Continue button
            ZeepButton(
                title: "ارسال کد تایید",
                style: .primary,
                size: .large,
                isLoading: authViewModel.isLoading
            ) {
                Task {
                    do {
                        try await authViewModel.startPhoneVerification(phone: phoneNumber)
                        withAnimation(.easeInOut) {
                            currentStep = .codeVerification
                        }
                    } catch {
                        // Error is handled by the observer
                    }
                }
            }
            .disabled(phoneNumber.count != 11 || authViewModel.isLoading)
            .opacity(phoneNumber.count != 11 || authViewModel.isLoading ? 0.6 : 1.0)
        }
    }
    
    // MARK: - Code Verification Content
    
    private var codeVerificationContent: some View {
        VStack(spacing: ZeepSpacing.xl) {
            // Icon and title
            VStack(spacing: ZeepSpacing.md) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.zeepPurple)
                
                Text("کد تایید را وارد کنید")
                    .font(.zeepHeadlineMedium)
                    .foregroundColor(.zeepWhite)
                
                Text("کد ارسال شده به \(phoneNumber)")
                    .font(.zeepBodySmall)
                    .foregroundColor(.zeepSoftGrey)
            }
            
            // Code input
            VStack(spacing: ZeepSpacing.md) {
                TextField("کد ۴ رقمی", text: $verificationCode)
                    .keyboardType(.numberPad)
                    .font(.zeepBodyLarge)
                    .foregroundColor(.zeepWhite)
                    .padding(.horizontal, ZeepSpacing.md)
                    .padding(.vertical, ZeepSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: ZeepRadius.md)
                            .fill(Color.zeepCharcoal.opacity(0.5))
                            .overlay(
                                RoundedRectangle(cornerRadius: ZeepRadius.md)
                                    .stroke(Color.zeepSoftGrey.opacity(0.3), lineWidth: 1)
                            )
                    )
                
                // Resend button
                if authViewModel.countdownTimer == 0 {
                    Button("ارسال مجدد") {
                        Task {
                            do {
                                try await authViewModel.resendOTP()
                            } catch {
                                // Error is handled by the observer
                            }
                        }
                    }
                    .font(.zeepCaptionMedium)
                    .foregroundColor(.zeepPurple)
                } else {
                    Text("ارسال مجدد بعد از \(authViewModel.countdownTimer) ثانیه")
                        .font(.zeepCaptionSmall)
                        .foregroundColor(.zeepSoftGrey)
                }
            }
            
            Spacer()
            
            // Verify button
            ZeepButton(
                title: "تایید",
                style: .primary,
                size: .large,
                isLoading: authViewModel.isLoading
            ) {
                Task {
                    do {
                        try await authViewModel.verifyOTP(code: verificationCode)
                        withAnimation(.easeInOut) {
                            currentStep = .profileSetup
                        }
                    } catch {
                        // Error is handled by the observer
                    }
                }
            }
            .disabled(verificationCode.count != 4 || authViewModel.isLoading)
            .opacity(verificationCode.count != 4 || authViewModel.isLoading ? 0.6 : 1.0)
        }
    }
    
    // MARK: - Profile Setup Content
    
    private var profileSetupContent: some View {
        VStack(spacing: ZeepSpacing.xl) {
            // Icon and title
            VStack(spacing: ZeepSpacing.md) {
                Image(systemName: "person.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.zeepPurple)
                
                Text("اطلاعات خود را تکمیل کنید")
                    .font(.zeepHeadlineMedium)
                    .foregroundColor(.zeepWhite)
                
                Text("این اطلاعات به بهبود خدمات ما کمک می‌کند")
                    .font(.zeepBodySmall)
                    .foregroundColor(.zeepSoftGrey)
            }
            
            // Profile form
            VStack(spacing: ZeepSpacing.md) {
                // Name
                VStack(alignment: .leading, spacing: ZeepSpacing.xs) {
                    Text("نام و نام خانوادگی")
                        .font(.zeepBodySmall)
                        .foregroundColor(.zeepSoftGrey)
                    
                    TextField("نام و نام خانوادگی", text: $authViewModel.currentUser?.name ?? "")
                        .font(.zeepBodyLarge)
                        .foregroundColor(.zeepWhite)
                        .padding(.horizontal, ZeepSpacing.md)
                        .padding(.vertical, ZeepSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: ZeepRadius.md)
                                .fill(Color.zeepCharcoal.opacity(0.5))
                                .overlay(
                                    RoundedRectangle(cornerRadius: ZeepRadius.md)
                                        .stroke(Color.zeepSoftGrey.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
                
                // Birth date
                VStack(alignment: .leading, spacing: ZeepSpacing.xs) {
                    Text("تاریخ تولد")
                        .font(.zeepBodySmall)
                        .foregroundColor(.zeepSoftGrey)
                    
                    Text("۱۳۸۵/۰۵/۱۵")
                        .font(.zeepBodyLarge)
                        .foregroundColor(.zeepWhite)
                        .padding(.horizontal, ZeepSpacing.md)
                        .padding(.vertical, ZeepSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: ZeepRadius.md)
                                .fill(Color.zeepCharcoal.opacity(0.5))
                                .overlay(
                                    RoundedRectangle(cornerRadius: ZeepRadius.md)
                                        .stroke(Color.zeepSoftGrey.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
                
                // Activity level
                VStack(alignment: .leading, spacing: ZeepSpacing.xs) {
                    Text("سطح فعالیت")
                        .font(.zeepBodySmall)
                        .foregroundColor(.zeepSoftGrey)
                    
                    HStack(spacing: ZeepSpacing.sm) {
                        ForEach(ActivityLevel.allCases, id: \.self) { level in
                            activityLevelButton(level)
                        }
                    }
                }
            }
            
            Spacer()
            
            // Continue button
            ZeepButton(
                title: "شروع استفاده",
                style: .primary,
                size: .large,
                isLoading: authViewModel.isLoading
            ) {
                withAnimation(.easeInOut) {
                    currentStep = .complete
                }
            }
        }
    }
    
    // MARK: - Complete Content
    
    private var completeContent: some View {
        VStack(spacing: ZeepSpacing.xl) {
            // Success icon
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.zeepSuccess)
                .shadow(color: .zeepSuccess.opacity(0.3), radius: 20, x: 0, y: 0)
            
            // Title and message
            VStack(spacing: ZeepSpacing.md) {
                Text("به زیپ خوش آمدید!")
                    .font(.zeepDisplayLarge)
                    .foregroundColor(.zeepWhite)
                
                Text("حالا می‌توانید از تمام ویژگی‌های اپلیکیشن استفاده کنید")
                    .font(.zeepBodyMedium)
                    .foregroundColor(.zeepSoftGrey)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            // Get started button
            ZeepButton(
                title: "شروع استفاده",
                style: .primary,
                size: .large
            ) {
                dismiss()
            }
        }
    }
    
    // MARK: - Helper Views
    
    private func featureRow(icon: String, title: String, description: String) -> some View {
        HStack(spacing: ZeepSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.zeepPurple)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.zeepBodyMedium)
                    .foregroundColor(.zeepWhite)
                
                Text(description)
                    .font(.zeepCaptionMedium)
                    .foregroundColor(.zeepSoftGrey)
            }
            
            Spacer()
        }
    }
    
    private func activityLevelButton(_ level: ActivityLevel) -> some View {
        Button(action: {
            // TODO: Update activity level
        }) {
            VStack(spacing: 4) {
                Image(systemName: level.icon)
                    .font(.system(size: 20))
                
                Text(level.persianName)
                    .font(.zeepCaptionSmall)
            }
            .foregroundColor(.zeepWhite)
            .padding(.horizontal, ZeepSpacing.md)
            .padding(.vertical, ZeepSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: ZeepRadius.md)
                    .fill(Color.zeepCharcoal.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: ZeepRadius.md)
                            .stroke(Color.zeepSoftGrey.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - Onboarding Step Enum

enum OnboardingStep: Int, CaseIterable {
    case welcome
    case phoneVerification
    case codeVerification
    case profileSetup
    case complete
    
    var title: String {
        switch self {
        case .welcome:
            return "به زیپ خوش آمدید"
        case .phoneVerification:
            return "شماره تلفن"
        case .codeVerification:
            return "تایید شماره"
        case .profileSetup:
            return "پروفایل"
        case .complete:
            return "شروع استفاده"
        }
    }
    
    func previous() -> OnboardingStep {
        guard let index = rawValue - 1, index >= 0 else { return self }
        return OnboardingStep(rawValue: index) ?? self
    }
}

// MARK: - Activity Level Enum

enum ActivityLevel: String, CaseIterable {
    case sedentary = "sedentary"
    case light = "light"
    case moderate = "moderate"
    case active = "active"
    case veryActive = "very_active"
    
    var persianName: String {
        switch self {
        case .sedentary: return "بی‌تحرک"
        case .light: return "کم‌تحرک"
        case .moderate: return "متوسط"
        case .active: return "فعال"
        case .veryActive: return "بسیار فعال"
        }
    }
    
    var icon: String {
        switch self {
        case .sedentary: return "person.fill"
        case .light: return "figure.walk"
        case .moderate: return "figure.run"
        case .active: return "figure.strengthtraining.traditional"
        case .veryActive: return "figure.strengthtraining.functional"
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingView()
}
