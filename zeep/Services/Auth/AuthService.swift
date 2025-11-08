//
//  AuthService.swift
//  zeep
//
//  Authentication Service
//  Handles user authentication with OTP SMS flow
//

import Foundation
import Combine

// MARK: - Authentication Service

@MainActor
class AuthService: ObservableObject {
    // MARK: - Published Properties
    
    @Published var isAuthenticated = false
    @Published var currentUser: UserProfile?
    @Published var isLoading = false
    @Published var error: AuthError?
    
    // Phone verification state
    @Published var phoneNumber = ""
    @Published var verificationCode = ""
    @Published var isCodeSent = false
    @Published var isCodeVerified = false
    @Published var countdownTimer: Int = 0
    @Published var isTimerRunning = false
    
    // MARK: - Private Properties
    
    private let apiService = APIService.shared
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        checkExistingSession()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    // MARK: - Public Methods
    
    /// Check if user has existing session
    func checkExistingSession() {
        if let token = KeychainManager.shared.getAuthToken(),
           let userId = KeychainManager.shared.getUserId() {
            Task {
                await validateSession(token: token, userId: userId)
            }
        }
    }
    
    /// Start phone number verification
    func startPhoneVerification(phone: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        // Validate phone number
        guard isValidPhoneNumber(phone) else {
            throw AuthError.invalidPhoneNumber
        }
        
        // Send OTP via SMS
        let response = try await apiService.sendOTP(phone: phone)
        
        if response.success {
            phoneNumber = phone
            isCodeSent = true
            startCountdownTimer()
        } else {
            throw AuthError.otpSendFailed(response.message)
        }
    }
    
    /// Verify OTP code
    func verifyOTP(code: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        guard isCodeSent else {
            throw AuthError.noCodeSent
        }
        
        let response = try await apiService.verifyOTP(phone: phoneNumber, code: code)
        
        if response.success {
            // Store auth data
            KeychainManager.shared.saveAuthToken(response.token)
            KeychainManager.shared.saveUserId(response.userId)
            
            // Create or get user profile
            currentUser = try await createUserOrGetProfile(userId: response.userId)
            
            isAuthenticated = true
            isCodeVerified = true
            
            // Stop timer
            stopCountdownTimer()
        } else {
            throw AuthError.invalidOTP(response.message)
        }
    }
    
    /// Resend OTP code
    func resendOTP() async throws {
        guard !isTimerRunning else { return }
        
        try await startPhoneVerification(phone: phoneNumber)
    }
    
    /// Logout user
    func logout() {
        // Clear auth data
        KeychainManager.shared.deleteAuthToken()
        KeychainManager.shared.deleteUserId()
        
        // Reset state
        isAuthenticated = false
        currentUser = nil
        phoneNumber = ""
        verificationCode = ""
        isCodeSent = false
        isCodeVerified = false
        stopCountdownTimer()
    }
    
    // MARK: - Private Methods
    
    private func validateSession(token: String, userId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let user = try await apiService.validateToken(token: token, userId: userId)
            currentUser = user
            isAuthenticated = true
        } catch {
            // Token is invalid, clear it
            KeychainManager.shared.deleteAuthToken()
            KeychainManager.shared.deleteUserId()
        }
    }
    
    private func createUserOrGetProfile(userId: String) async throws -> UserProfile {
        do {
            // Try to get existing profile
            return try await apiService.getUserProfile(userId: userId)
        } catch {
            // Profile doesn't exist, create new one
            let profile = UserProfile(
                id: userId,
                name: "",
                email: "",
                phone: phoneNumber,
                dateOfBirth: nil,
                gender: .unknown,
                height: nil,
                weight: nil,
                activityLevel: .moderate,
                goals: [],
                createdAt: Date(),
                updatedAt: Date()
            )
            
            return try await apiService.createUserProfile(profile: profile)
        }
    }
    
    // MARK: - Timer Methods
    
    private func startCountdownTimer() {
        countdownTimer = 60
        isTimerRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.countdownTimer > 0 {
                self.countdownTimer -= 1
            } else {
                self.stopCountdownTimer()
            }
        }
    }
    
    private func stopCountdownTimer() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
    }
    
    // MARK: - Validation
    
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        // Simple validation for Iranian phone numbers
        let phoneRegex = "^09\\d{9}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return predicate.evaluate(with: phone)
    }
}

// MARK: - Authentication Error

enum AuthError: LocalizedError {
    case invalidPhoneNumber
    case noCodeSent
    case invalidOTP(String)
    case otpSendFailed(String)
    case networkError(Error)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidPhoneNumber:
            return "شماره تلفن نامعتبر است. لطفاً شماره موبایل معتبر وارد کنید."
        case .noCodeSent:
            return "کد تایید ارسال نشده است."
        case .invalidOTP(let message):
            return "کد تایید اشتباه است. \(message)"
        case .otpSendFailed(let message):
            return "ارسال کد تایید با خطا مواجه شد. \(message)"
        case .networkError(let error):
            return "خطای شبکه: \(error.localizedDescription)"
        case .unknown:
            return "خطای ناشناخته در احراز هویت."
        }
    }
}

// MARK: - API Response Models

struct OTPResponse: Codable {
    let success: Bool
    let token: String?
    let userId: String?
    let message: String
}

struct UserProfileResponse: Codable {
    let success: Bool
    let user: UserProfile
    let message: String
}

// MARK: - Mock Service (for testing)

#if DEBUG
extension AuthService {
    /// Create mock authenticated service for previews
    static func mockAuthenticated() -> AuthService {
        let service = AuthService()
        service.isAuthenticated = true
        service.currentUser = UserProfile.mock()
        return service
    }
    
    /// Create mock unauthenticated service for previews
    static func mockUnauthenticated() -> AuthService {
        return AuthService()
    }
}
#endif
