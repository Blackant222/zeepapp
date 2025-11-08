//
//  APIService.swift
//  zeep
//
//  API Service
//  Handles all network requests to the backend
//

import Foundation
import Combine

// MARK: - API Service

@MainActor
class APIService: ObservableObject {
    // MARK: - Properties
    
    static let shared = APIService()
    
    @Published var baseURL = "http://localhost:3000/api"
    @Published var isConnected = false
    @Published var lastError: APIError?
    
    private let session = URLSession.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    private init() {
        checkConnectivity()
    }
    
    // MARK: - Authentication Methods
    
    /// Send OTP to phone number
    func sendOTP(phone: String) async throws -> OTPResponse {
        let endpoint = "\(baseURL)/auth/send-otp"
        let body = ["phone": phone]
        
        let response: OTPResponse = try await performRequest(
            endpoint: endpoint,
            method: "POST",
            body: body
        )
        
        return response
    }
    
    /// Verify OTP code
    func verifyOTP(phone: String, code: String) async throws -> OTPResponse {
        let endpoint = "\(baseURL)/auth/verify-otp"
        let body = ["phone": phone, "code": code]
        
        let response: OTPResponse = try await performRequest(
            endpoint: endpoint,
            method: "POST",
            body: body
        )
        
        return response
    }
    
    /// Validate authentication token
    func validateToken(token: String, userId: String) async throws -> UserProfile {
        let endpoint = "\(baseURL)/auth/validate"
        
        let response: UserProfileResponse = try await performAuthenticatedRequest(
            endpoint: endpoint,
            method: "POST",
            body: ["token": token, "userId": userId]
        )
        
        return response.user
    }
    
    // MARK: - User Profile Methods
    
    /// Get user profile
    func getUserProfile(userId: String) async throws -> UserProfile {
        let endpoint = "\(baseURL)/users/\(userId)"
        
        let response: UserProfileResponse = try await performRequest(
            endpoint: endpoint,
            method: "GET"
        )
        
        return response.user
    }
    
    /// Create or update user profile
    func createUserProfile(profile: UserProfile) async throws -> UserProfile {
        let endpoint = "\(baseURL)/users"
        let body = profile.toDictionary()
        
        let response: UserProfileResponse = try await performRequest(
            endpoint: endpoint,
            method: "POST",
            body: body
        )
        
        return response.user
    }
    
    /// Update user profile
    func updateUserProfile(profile: UserProfile) async throws -> UserProfile {
        let endpoint = "\(baseURL)/users/\(profile.id)"
        let body = profile.toDictionary()
        
        let response: UserProfileResponse = try await performAuthenticatedRequest(
            endpoint: endpoint,
            method: "PUT",
            body: body
        )
        
        return response.user
    }
    
    // MARK: - Health Data Methods
    
    /// Submit health samples
    func submitHealthSamples(samples: [HealthSample]) async throws -> Bool {
        let endpoint = "\(baseURL)/health/samples"
        let body = samples.map { $0.toDictionary() }
        
        let response: GenericAPIResponse = try await performAuthenticatedRequest(
            endpoint: endpoint,
            method: "POST",
            body: body
        )
        
        return response.success
    }
    
    /// Get health samples for date range
    func getHealthSamples(
        userId: String,
        startDate: Date,
        endDate: Date,
        metricType: HealthMetricType? = nil
    ) async throws -> [HealthSample] {
        let endpoint = "\(baseURL)/health/samples"
        let params = [
            "userId": userId,
            "startDate": ISO8601DateFormatter().string(from: startDate),
            "endDate": ISO8601DateFormatter().string(from: endDate)
        ]
        
        if let metricType = metricType {
            params["metricType"] = metricType.rawValue
        }
        
        let response: HealthSamplesResponse = try await performRequest(
            endpoint: endpoint,
            method: "GET",
            params: params
        )
        
        return response.samples
    }
    
    /// Get health summary for date range
    func getHealthSummary(
        userId: String,
        startDate: Date,
        endDate: Date
    ) async throws -> HealthSummary {
        let endpoint = "\(baseURL)/health/summary"
        let params = [
            "userId": userId,
            "startDate": ISO8601DateFormatter().string(from: startDate),
            "endDate": ISO8601DateFormatter().string(from: endDate)
        ]
        
        let response: HealthSummaryResponse = try await performRequest(
            endpoint: endpoint,
            method: "GET",
            params: params
        )
        
        return response.summary
    }
    
    // MARK: - AI Methods
    
    /// Generate insights from health data
    func generateInsights(userId: String, healthData: [HealthSample]) async throws -> [Insight] {
        let endpoint = "\(baseURL)/ai/insights"
        let body = [
            "userId": userId,
            "healthData": healthData.map { $0.toDictionary() }
        ]
        
        let response: InsightsResponse = try await performAuthenticatedRequest(
            endpoint: endpoint,
            method: "POST",
            body: body
        )
        
        return response.insights
    }
    
    /// Generate action plan
    func generateActionPlan(userId: String, insights: [Insight]) async throws -> ActionPlan {
        let endpoint = "\(baseURL)/ai/action-plan"
        let body = [
            "userId": userId,
            "insights": insights.map { $0.toDictionary() }
        ]
        
        let response: ActionPlanResponse = try await performAuthenticatedRequest(
            endpoint: endpoint,
            method: "POST",
            body: body
        )
        
        return response.actionPlan
    }
    
    // MARK: - Private Methods
    
    private func performRequest<T: Codable>(
        endpoint: String,
        method: String,
        body: [String: Any]? = nil,
        params: [String: String]? = nil
    ) async throws -> T {
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add query parameters
        if let params = params, !params.isEmpty {
            var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
            components.queryItems = params.map { key, value in
                URLQueryItem(name: key, value: value)
            }
            request.url = components.url
        }
        
        // Add body
        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw APIError.serverError(httpResponse.statusCode)
            }
            
            let decodedResponse = try JSONDecoder().decode(T.self, from: data)
            return decodedResponse
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    private func performAuthenticatedRequest<T: Codable>(
        endpoint: String,
        method: String,
        body: [String: Any]? = nil,
        params: [String: String]? = nil
    ) async throws -> T {
        guard let token = KeychainManager.shared.getAuthToken() else {
            throw APIError.unauthorized
        }
        
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        // Add query parameters
        if let params = params, !params.isEmpty {
            var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
            components.queryItems = params.map { key, value in
                URLQueryItem(name: key, value: value)
            }
            request.url = components.url
        }
        
        // Add body
        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                if httpResponse.statusCode == 401 {
                    throw APIError.unauthorized
                }
                throw APIError.serverError(httpResponse.statusCode)
            }
            
            let decodedResponse = try JSONDecoder().decode(T.self, from: data)
            return decodedResponse
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    private func checkConnectivity() {
        // Simple connectivity check
        Task {
            do {
                let endpoint = "\(baseURL)/health"
                _ = try await performRequest(endpoint: endpoint, method: "GET")
                isConnected = true
            } catch {
                isConnected = false
            }
        }
    }
}

// MARK: - API Error

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case serverError(Int)
    case networkError(Error)
    case encodingError(Error)
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "آدرس سرور نامعتبر است."
        case .invalidResponse:
            return "پاسخ سرور نامعتبر است."
        case .unauthorized:
            return "احراز هویت ناموفق. لطفاً دوباره وارد شوید."
        case .serverError(let code):
            return "خطای سرور: \(code)"
        case .networkError(let error):
            return "خطای شبکه: \(error.localizedDescription)"
        case .encodingError(let error):
            return "خطای کدگذاری: \(error.localizedDescription)"
        case .decodingError(let error):
            return "خطای解码: \(error.localizedDescription)"
        }
    }
}

// MARK: - API Response Models

struct GenericAPIResponse: Codable {
    let success: Bool
    let message: String?
}

struct HealthSamplesResponse: Codable {
    let success: Bool
    let samples: [HealthSample]
    let message: String?
}

struct HealthSummaryResponse: Codable {
    let success: Bool
    let summary: HealthSummary
    let message: String?
}

struct InsightsResponse: Codable {
    let success: Bool
    let insights: [Insight]
    let message: String?
}

struct ActionPlanResponse: Codable {
    let success: Bool
    let actionPlan: ActionPlan
    let message: String?
}

// MARK: - Health Summary Model

struct HealthSummary: Codable {
    let userId: String
    let period: DateRange
    let totalSteps: Int
    let avgHeartRate: Double
    let avgHRV: Double
    let totalSleepHours: Double
    let stressLevel: StressLevel
    let activityScore: Double
    let caloriesBurned: Double
}

struct DateRange: Codable {
    let start: Date
    let end: Date
}

// MARK: - Mock Service (for testing)

#if DEBUG
extension APIService {
    /// Create mock API service for previews
    static func mock() -> APIService {
        let service = APIService()
        service.baseURL = "http://mock-api.com"
        return service
    }
}
#endif
