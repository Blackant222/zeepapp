//
//  ProfileView.swift
//  zeep
//
//  Profile View
//  User profile and settings management
//

import SwiftUI
import SwiftData

// MARK: - Profile View

struct ProfileView: View {
    // MARK: - Properties
    
    @StateObject private var viewModel = ProfileViewModel()
    @StateObject private var localeManager = LocaleManager.shared
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ZeepSpacing.xl) {
                    // Profile Header
                    profileHeader
                    
                    // Health Stats
                    healthStatsCard
                    
                    // Settings Sections
                    healthKitSection
                    preferencesSection
                    dataSection
                    aboutSection
                }
                .padding(.horizontal, ZeepSpacing.screenPadding)
                .padding(.bottom, ZeepSpacing.xxxl)
            }
            .background(Color.backgroundGradient)
            .navigationTitle("پروفایل")
            .navigationBarTitleDisplayMode(.large)
        }
        .rtlLayout()
        .task {
            await viewModel.loadProfile()
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        LiquidGlassCard(style: .prominent) {
            HStack(spacing: ZeepSpacing.lg) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.zeepPurple, Color.zeepPurple.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    Text(viewModel.initials)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.zeepWhite)
                }
                
                // Info
                VStack(alignment: .leading, spacing: ZeepSpacing.xs) {
                    Text(viewModel.displayName)
                        .font(.zeepHeadlineMedium)
                        .foregroundColor(.zeepWhite)
                    
                    Text("\(viewModel.age) ساله • \(viewModel.gender)")
                        .font(.zeepBodySmall)
                        .foregroundColor(.zeepSoftGrey)
                    
                    if let email = viewModel.email {
                        Text(email)
                            .font(.zeepCaptionMedium)
                            .foregroundColor(.zeepSoftGrey)
                    }
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Health Stats
    
    private var healthStatsCard: some View {
        LiquidGlassCard(style: .standard) {
            VStack(alignment: .leading, spacing: ZeepSpacing.md) {
                Text("اطلاعات سلامتی")
                    .font(.zeepHeadlineSmall)
                    .foregroundColor(.zeepWhite)
                
                HStack(spacing: ZeepSpacing.xl) {
                    healthStatItem(
                        icon: "ruler.fill",
                        title: "قد",
                        value: viewModel.height
                    )
                    
                    healthStatItem(
                        icon: "scalemass.fill",
                        title: "وزن",
                        value: viewModel.weight
                    )
                    
                    healthStatItem(
                        icon: "person.fill",
                        title: "BMI",
                        value: viewModel.bmi
                    )
                }
            }
        }
    }
    
    private func healthStatItem(icon: String, title: String, value: String) -> some View {
        VStack(spacing: ZeepSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.zeepPurple)
            
            Text(value)
                .font(.zeepNumericMedium)
                .foregroundColor(.zeepWhite)
            
            Text(title)
                .font(.zeepCaptionSmall)
                .foregroundColor(.zeepSoftGrey)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - HealthKit Section
    
    private var healthKitSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("HealthKit")
                .font(.zeepHeadlineSmall)
                .foregroundColor(.zeepWhite)
            
            settingsRow(
                icon: "heart.text.square.fill",
                title: "مجوزهای HealthKit",
                subtitle: "مدیریت دسترسی به داده‌های سلامتی",
                color: .zeepError
            ) {
                viewModel.manageHealthKitPermissions()
            }
            
            settingsRow(
                icon: "arrow.triangle.2.circlepath",
                title: "همگام‌سازی داده‌ها",
                subtitle: "آخرین همگام‌سازی: \(viewModel.lastSync)",
                color: .zeepInfo
            ) {
                Task {
                    await viewModel.syncHealthData()
                }
            }
        }
    }
    
    // MARK: - Preferences Section
    
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("تنظیمات")
                .font(.zeepHeadlineSmall)
                .foregroundColor(.zeepWhite)
            
            settingsToggle(
                icon: "moon.fill",
                title: "حالت تاریک",
                subtitle: "تم رنگی برنامه",
                isOn: $viewModel.isDarkMode,
                color: .zeepInfo
            )
            
            settingsToggle(
                icon: "textformat.123",
                title: "اعداد فارسی",
                subtitle: "استفاده از اعداد فارسی",
                isOn: $viewModel.usePersianNumerals,
                color: .zeepPurple
            )
            
            settingsRow(
                icon: "bell.fill",
                title: "اعلان‌ها",
                subtitle: "مدیریت اعلان‌های برنامه",
                color: .zeepWarning
            ) {
                viewModel.manageNotifications()
            }
        }
    }
    
    // MARK: - Data Section
    
    private var dataSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("داده‌ها")
                .font(.zeepHeadlineSmall)
                .foregroundColor(.zeepWhite)
            
            settingsRow(
                icon: "square.and.arrow.up.fill",
                title: "خروجی داده‌ها",
                subtitle: "دانلود تمام داده‌های خود",
                color: .zeepSuccess
            ) {
                viewModel.exportData()
            }
            
            settingsRow(
                icon: "trash.fill",
                title: "حذف حساب",
                subtitle: "حذف دائمی حساب و داده‌ها",
                color: .zeepError
            ) {
                viewModel.deleteAccount()
            }
        }
    }
    
    // MARK: - About Section
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: ZeepSpacing.md) {
            Text("درباره")
                .font(.zeepHeadlineSmall)
                .foregroundColor(.zeepWhite)
            
            settingsRow(
                icon: "info.circle.fill",
                title: "درباره Zeep",
                subtitle: "نسخه \(viewModel.appVersion)",
                color: .zeepInfo
            ) {
                viewModel.showAbout()
            }
            
            settingsRow(
                icon: "doc.text.fill",
                title: "حریم خصوصی",
                subtitle: "سیاست حریم خصوصی",
                color: .zeepSoftGrey
            ) {
                viewModel.showPrivacyPolicy()
            }
            
            settingsRow(
                icon: "envelope.fill",
                title: "پشتیبانی",
                subtitle: "تماس با پشتیبانی",
                color: .zeepPurple
            ) {
                viewModel.contactSupport()
            }
        }
    }
    
    // MARK: - Settings Row
    
    private func settingsRow(
        icon: String,
        title: String,
        subtitle: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        AnimatedGlassCard(style: .standard, action: action) {
            HStack(spacing: ZeepSpacing.md) {
                // Icon
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(color)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.zeepBodyMedium)
                        .foregroundColor(.zeepWhite)
                    
                    Text(subtitle)
                        .font(.zeepCaptionMedium)
                        .foregroundColor(.zeepSoftGrey)
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: RTLHelper.chevronIcon(direction: .forward))
                    .font(.system(size: 14))
                    .foregroundColor(.zeepSoftGrey)
            }
        }
    }
    
    // MARK: - Settings Toggle
    
    private func settingsToggle(
        icon: String,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>,
        color: Color
    ) -> some View {
        LiquidGlassCard(style: .standard) {
            HStack(spacing: ZeepSpacing.md) {
                // Icon
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(color)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.zeepBodyMedium)
                        .foregroundColor(.zeepWhite)
                    
                    Text(subtitle)
                        .font(.zeepCaptionMedium)
                        .foregroundColor(.zeepSoftGrey)
                }
                
                Spacer()
                
                // Toggle
                Toggle("", isOn: isOn)
                    .labelsHidden()
                    .tint(.zeepPurple)
                    .onChange(of: isOn.wrappedValue) { _, _ in
                        ZeepHaptics.selection()
                    }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ProfileView()
        .modelContainer(for: [
            UserProfile.self
        ], inMemory: true)
}
