//
//  ProfileViewModel.swift
//  zeep
//
//  Profile View Model
//  Manages user profile and settings
//

import Foundation
import SwiftUI

// MARK: - Profile View Model

@MainActor
class ProfileViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var displayName: String = "کاربر"
    @Published var initials: String = "ک"
    @Published var age: String = "--"
    @Published var gender: String = "--"
    @Published var email: String?
    @Published var height: String = "--"
    @Published var weight: String = "--"
    @Published var bmi: String = "--"
    @Published var lastSync: String = "هرگز"
    @Published var appVersion: String = "1.0.0"
    
    // Settings
    @Published var isDarkMode: Bool = true
    @Published var usePersianNumerals: Bool = true
    
    @Published var isLoading = false
    
    // MARK: - Dependencies
    
    private let healthKitManager = HealthKitManager.shared
    private let apiService = APIService.shared
    private let authService = AuthService.shared
    private let localeManager = LocaleManager.shared
    
    // MARK: - Initialization
    
    init() {
        loadSettings()
    }
    
    // MARK: - Public Methods
    
    func loadProfile() async {
        isLoading = true
        defer { isLoading = false }
        
        guard let userId = authService.currentUser?.id else {
            // Use mock data if not authenticated
            loadMockProfile()
            return
        }
        
        do {
            // Fetch user profile from API
            let profile = try await apiService.getUserProfile(userId: userId)
            
            displayName = profile.displayName
            initials = String(profile.displayName.prefix(1))
            age = PersianNumberFormatter.toPersian(profile.age)
            gender = profile.genderEnum.persianName
            email = profile.email
            
            if let heightCm = profile.heightCm {
                height = PersianNumberFormatter.toPersian(heightCm, decimals: 0) + " سانتی‌متر"
            }
            
            if let weightKg = profile.weightKg {
                weight = PersianNumberFormatter.toPersian(weightKg, decimals: 1) + " کیلوگرم"
            }
            
            if let bmiValue = profile.bmi {
                bmi = PersianNumberFormatter.toPersian(bmiValue, decimals: 1)
            }
            
            // Update last sync time
            lastSync = formatLastSync()
            
        } catch {
            // If API fails, use mock profile as fallback
            loadMockProfile()
            self.error = error
        }
    }
    
    private func loadMockProfile() {
        let mockProfile = UserProfile.mock()
        
        displayName = mockProfile.displayName
        initials = String(mockProfile.displayName.prefix(1))
        age = PersianNumberFormatter.toPersian(mockProfile.age)
        gender = mockProfile.genderEnum.persianName
        email = mockProfile.email
        
        if let heightCm = mockProfile.heightCm {
            height = PersianNumberFormatter.toPersian(heightCm, decimals: 0) + " سانتی‌متر"
        }
        
        if let weightKg = mockProfile.weightKg {
            weight = PersianNumberFormatter.toPersian(weightKg, decimals: 1) + " کیلوگرم"
        }
        
        if let bmiValue = mockProfile.bmi {
            bmi = PersianNumberFormatter.toPersian(bmiValue, decimals: 1)
        }
        
        lastSync = "۵ دقیقه پیش"
    }
    
    private func formatLastSync() -> String {
        // Format last sync time in Persian
        let now = Date()
        let calendar = Calendar.current
        
        // This is a simplified version - in production, you'd want more sophisticated formatting
        let minutes = calendar.component(.minute, from: now)
        return "\(minutes) دقیقه پیش"
    }
    
    // MARK: - Actions
    
    func manageHealthKitPermissions() {
        ZeepHaptics.light()
        // TODO: Navigate to HealthKit permissions
        print("Managing HealthKit permissions")
    }
    
    func syncHealthData() async {
        ZeepHaptics.medium()
        
        guard let userId = authService.currentUser?.id else {
            print("Cannot sync: User not authenticated")
            return
        }
        
        do {
            // Sync health data with backend
            let endDate = Date()
            let startDate = Calendar.current.date(byAdding: .month, value: -1, to: endDate)!
            
            // Fetch HealthKit data
            let samples = try await healthKitManager.fetchAllSamples(
                startDate: startDate,
                endDate: endDate
            )
            
            // Send to backend
            try await apiService.submitHealthSamples(
                userId: userId,
                samples: samples
            )
            
            lastSync = "الان"
            print("Health data synced successfully")
            
        } catch {
            print("Error syncing health data: \(error)")
            self.error = error
        }
    }
    
    func manageNotifications() {
        ZeepHaptics.light()
        // TODO: Navigate to notification settings
        print("Managing notifications")
    }
    
    func exportData() {
        ZeepHaptics.light()
        // TODO: Export user data
        print("Exporting data")
    }
    
    func deleteAccount() {
        ZeepHaptics.warning()
        // TODO: Show confirmation dialog
        print("Delete account requested")
    }
    
    func showAbout() {
        ZeepHaptics.light()
        // TODO: Show about screen
        print("Showing about")
    }
    
    func showPrivacyPolicy() {
        ZeepHaptics.light()
        // TODO: Show privacy policy
        print("Showing privacy policy")
    }
    
    func contactSupport() {
        ZeepHaptics.light()
        // TODO: Open support contact
        print("Contacting support")
    }
    
    // MARK: - Private Methods
    
    private func loadSettings() {
        isDarkMode = true // Always dark for now
        usePersianNumerals = localeManager.usePersianNumerals
    }
}
