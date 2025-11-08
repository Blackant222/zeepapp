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
    
    func sendOTP(phone: String) async throws -> AuthResponse {
        let endpoint = "\(baseURL)/auth/send-otp"
        let body = ["phone": phone]
        return try await performRequest(endpoint: endpoint, method: "POST", body: body)
    }
    
    func verifyOTP(phone: String, code: String) async throws -> AuthResponse {
        let endpoint = "\(baseURL)/auth/verify-otp"
        let body = ["phone": phone, "code": code]
        return try await performRequest(endpoint: endpoint, method: "POST", body: body)
    }
    
    func getUserProfile() async throws -> UserResponse {
        let endpoint = "\(baseURL)/users/profile"
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "GET")
    }
    
    func updateUserProfile(name: String?, email: String?, dateOfBirth: Date?, gender: String?, height: Double?, weight: Double?) async throws -> UserResponse {
        let endpoint = "\(baseURL)/users/profile"
        var body: [String: Any] = [:]
        if let name = name { body["name"] = name }
        if let email = email { body["email"] = email }
        if let dateOfBirth = dateOfBirth { body["date_of_birth"] = ISO8601DateFormatter().string(from: dateOfBirth) }
        if let gender = gender { body["gender"] = gender }
        if let height = height { body["height"] = height }
        if let weight = weight { body["weight"] = weight }
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "PUT", body: body)
    }
    
    // MARK: - Health Data Methods
    
    func syncHealthData(samples: [[String: Any]]) async throws -> SyncResponse {
        let endpoint = "\(baseURL)/health/sync"
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "POST", body: ["samples": samples])
    }
    
    func getHealthData(metricType: String?, startDate: Date?, endDate: Date?, limit: Int = 100) async throws -> HealthDataResponse {
        let endpoint = "\(baseURL)/health/data"
        var params: [String: String] = ["limit": "\(limit)"]
        if let metricType = metricType { params["metric_type"] = metricType }
        if let startDate = startDate { params["start_date"] = ISO8601DateFormatter().string(from: startDate) }
        if let endDate = endDate { params["end_date"] = ISO8601DateFormatter().string(from: endDate) }
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "GET", params: params)
    }
    
    func getLatestMetrics() async throws -> LatestMetricsResponse {
        let endpoint = "\(baseURL)/health/latest"
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "GET")
    }
    
    // MARK: - AI Methods
    
    func getInsights(category: String? = nil, severity: String? = nil, acknowledged: Bool? = nil) async throws -> InsightsResponse {
        let endpoint = "\(baseURL)/ai/insights"
        var params: [String: String] = [:]
        if let category = category { params["category"] = category }
        if let severity = severity { params["severity"] = severity }
        if let acknowledged = acknowledged { params["acknowledged"] = acknowledged ? "true" : "false" }
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "GET", params: params)
    }
    
    func generateInsights() async throws -> InsightsResponse {
        let endpoint = "\(baseURL)/ai/insights/generate"
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "POST")
    }
    
    func acknowledgeInsight(id: String) async throws -> GenericAPIResponse {
        let endpoint = "\(baseURL)/ai/insights/\(id)/acknowledge"
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "PUT")
    }
    
    func getActionPlans(date: String? = nil) async throws -> ActionPlansResponse {
        let endpoint = "\(baseURL)/ai/action-plans"
        var params: [String: String] = [:]
        if let date = date { params["date"] = date }
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "GET", params: params)
    }
    
    func generateDailyPlan() async throws -> ActionPlansResponse {
        let endpoint = "\(baseURL)/ai/action-plans/generate"
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "POST")
    }
    
    func completeActionPlan(id: String) async throws -> GenericAPIResponse {
        let endpoint = "\(baseURL)/ai/action-plans/\(id)/complete"
        return try await performAuthenticatedRequest(endpoint: endpoint, method: "PUT")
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

struct AuthResponse: Codable {
    let success: Bool
    let token: String?
    let user: APIUser?
    let isNewUser: Bool?
    let message: String?
}

struct UserResponse: Codable {
    let success: Bool
    let user: APIUser
}

struct APIUser: Codable {
    let id: String
    let phone: String
    let name: String?
    let email: String?
    let date_of_birth: String?
    let gender: String?
    let height: Double?
    let weight: Double?
    let is_verified: Bool
}

struct SyncResponse: Codable {
    let success: Bool
    let count: Int
}

struct HealthDataResponse: Codable {
    let success: Bool
    let samples: [APISample]
}

struct APISample: Codable {
    let id: String
    let metric_type: String
    let value: Double
    let unit: String
    let timestamp: String
    let source: String
}

struct LatestMetricsResponse: Codable {
    let success: Bool
    let metrics: [APISample]
}

struct InsightsResponse: Codable {
    let success: Bool
    let insights: [APIInsight]
}

struct APIInsight: Codable {
    let id: String
    let category: String
    let severity: String
    let title: String
    let description: String
    let confidence: Double
    let is_acknowledged: Bool
    let created_at: String
}

struct ActionPlansResponse: Codable {
    let success: Bool
    let action_plans: [APIActionPlan]
}

struct APIActionPlan: Codable {
    let id: String
    let title: String
    let description: String?
    let action_type: String
    let scheduled_time: String?
    let duration_minutes: Int?
    let difficulty: String?
    let priority: Int
    let is_completed: Bool
    let date: String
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
