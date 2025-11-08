//
//  OpenRouterService.swift
//  zeep
//
//  OpenRouter AI Service for Insight Generation
//  Uses Gemini 2.5 Flash via OpenRouter for natural language insights
//

import Foundation

// MARK: - OpenRouter Service

@MainActor
class OpenRouterService: ObservableObject {
    // MARK: - Properties
    
    /// Singleton instance
    static let shared = OpenRouterService()
    
    /// OpenRouter API key (should be stored securely in production)
    private var apiKey: String {
        // TODO: Move to secure storage (Keychain)
        return ProcessInfo.processInfo.environment["OPENROUTER_API_KEY"] ?? ""
    }
    
    /// Base URL for OpenRouter API
    private let baseURL = "https://openrouter.ai/api/v1"
    
    /// Model to use (Gemini 2.5 Flash)
    private let model = "google/gemini-2.0-flash-exp:free"
    
    /// URLSession for network requests
    private let session: URLSession
    
    /// Request timeout
    private let timeout: TimeInterval = 30.0
    
    // MARK: - Initialization
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout * 2
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Public Methods
    
    /// Generate insights from health data using OpenRouter + Gemini
    /// - Parameters:
    ///   - userProfile: User profile with personalization data
    ///   - derivedFeatures: Recent derived features
    ///   - healthSamples: Recent health samples
    /// - Returns: Array of generated insights
    func generateInsights(
        userProfile: UserProfile,
        derivedFeatures: [DerivedFeature],
        healthSamples: [HealthSample]
    ) async throws -> [Insight] {
        // Build context for LLM
        let context = buildContext(
            userProfile: userProfile,
            derivedFeatures: derivedFeatures,
            healthSamples: healthSamples
        )
        
        // Create prompt
        let prompt = buildInsightPrompt(context: context)
        
        // Call OpenRouter API
        let response = try await callOpenRouter(prompt: prompt)
        
        // Parse response into insights
        let insights = try parseInsightsFromResponse(response, userId: userProfile.id.uuidString)
        
        return insights
    }
    
    /// Generate action plan from insights using OpenRouter + Gemini
    /// - Parameters:
    ///   - userProfile: User profile
    ///   - insights: Insights to base plan on
    /// - Returns: Generated action plan
    func generateActionPlan(
        userProfile: UserProfile,
        insights: [Insight]
    ) async throws -> ActionPlan {
        // Build context
        let context = buildActionPlanContext(
            userProfile: userProfile,
            insights: insights
        )
        
        // Create prompt
        let prompt = buildActionPlanPrompt(context: context)
        
        // Call OpenRouter API
        let response = try await callOpenRouter(prompt: prompt)
        
        // Parse response into action plan
        let plan = try parseActionPlanFromResponse(response, userId: userProfile.id.uuidString)
        
        return plan
    }
    
    // MARK: - Private Methods - Context Building
    
    private func buildContext(
        userProfile: UserProfile,
        derivedFeatures: [DerivedFeature],
        healthSamples: [HealthSample]
    ) -> String {
        var context = """
        # User Profile
        - Age: \(userProfile.age)
        - Gender: \(userProfile.genderEnum.displayName)
        - Activity Level: \(userProfile.activityLevelEnum.displayName)
        - Primary Goals: \(userProfile.parsedPrimaryGoals.map { $0.displayName }.joined(separator: ", "))
        - Health Conditions: \(userProfile.parsedHealthConditions.map { $0.displayName }.joined(separator: ", "))
        - Preferred Interventions: \(userProfile.parsedPreferredInterventions.map { $0.displayName }.joined(separator: ", "))
        
        # Recent Derived Features (Last 7 days)
        """
        
        for feature in derivedFeatures.prefix(10) {
            if let type = feature.featureTypeEnum {
                context += "\n- \(type.displayName): \(feature.value) \(feature.unit) (confidence: \(Int(feature.confidence * 100))%)"
            }
        }
        
        context += "\n\n# Recent Health Metrics Summary\n"
        
        // Group samples by metric type and calculate averages
        let groupedSamples = Dictionary(grouping: healthSamples) { $0.metricType }
        for (metricType, samples) in groupedSamples.prefix(10) {
            if let type = HealthMetricType(rawValue: metricType) {
                let avg = HealthSample.average(samples: samples) ?? 0
                let min = HealthSample.minimum(samples: samples) ?? 0
                let max = HealthSample.maximum(samples: samples) ?? 0
                context += "\n- \(type.displayName): avg=\(String(format: "%.1f", avg)), min=\(String(format: "%.1f", min)), max=\(String(format: "%.1f", max)) \(type.unit)"
            }
        }
        
        return context
    }
    
    private func buildActionPlanContext(
        userProfile: UserProfile,
        insights: [Insight]
    ) -> String {
        var context = """
        # User Profile
        - Age: \(userProfile.age)
        - Gender: \(userProfile.genderEnum.displayName)
        - Preferred Interventions: \(userProfile.parsedPreferredInterventions.map { $0.displayName }.joined(separator: ", "))
        
        # Current Insights
        """
        
        for insight in insights.prefix(5) {
            context += "\n- [\(insight.severityEnum.displayName)] \(insight.title): \(insight.explanation)"
        }
        
        return context
    }
    
    // MARK: - Private Methods - Prompt Building
    
    private func buildInsightPrompt(context: String) -> String {
        return """
        You are a health AI assistant analyzing user health data to generate personalized insights.
        
        \(context)
        
        Based on this data, generate 3-5 health insights in JSON format. Each insight should:
        1. Identify a pattern, trend, or concern
        2. Explain the cause and impact
        3. Be actionable and specific
        4. Include confidence score (0.0-1.0)
        
        Return ONLY a JSON array with this structure:
        [
          {
            "type": "stress_detected|poor_sleep|low_hrv|good_recovery|etc",
            "title": "Brief title in English",
            "explanation": "Detailed explanation",
            "severity": "info|success|warning|critical",
            "category": "stress|sleep|heart|activity|recovery|cycle",
            "confidence": 0.85,
            "relatedMetrics": ["heart_rate", "hrv"]
          }
        ]
        
        Focus on the most important insights. Be concise but informative.
        """
    }
    
    private func buildActionPlanPrompt(context: String) -> String {
        return """
        You are a health AI assistant creating a personalized daily action plan.
        
        \(context)
        
        Create a daily action plan with 2-4 specific, achievable actions. Return ONLY a JSON object:
        {
          "title": "Your Daily Plan",
          "description": "Brief description",
          "items": [
            {
              "title": "Action title",
              "description": "Detailed description",
              "actionType": "breathing|meditation|exercise|walking|stretching|sleep|rest|etc",
              "duration": 15,
              "difficulty": "easy|medium|hard",
              "priority": "low|medium|high|critical",
              "scheduledHour": 9
            }
          ]
        }
        
        Make actions specific, measurable, and aligned with user preferences.
        """
    }
    
    // MARK: - Private Methods - API Communication
    
    private func callOpenRouter(prompt: String) async throws -> String {
        guard !apiKey.isEmpty else {
            throw OpenRouterError.missingAPIKey
        }
        
        // Build request
        let url = URL(string: "\(baseURL)/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("zeep-ios/1.0", forHTTPHeaderField: "HTTP-Referer")
        request.setValue("Zeep Health App", forHTTPHeaderField: "X-Title")
        
        // Build request body
        let requestBody: [String: Any] = [
            "model": model,
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "temperature": 0.7,
            "max_tokens": 2000
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        // Make request
        let (data, response) = try await session.data(for: request)
        
        // Check response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenRouterError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw OpenRouterError.httpError(statusCode: httpResponse.statusCode)
        }
        
        // Parse response
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw OpenRouterError.invalidResponse
        }
        
        return content
    }
    
    // MARK: - Private Methods - Response Parsing
    
    private func parseInsightsFromResponse(_ response: String, userId: String) throws -> [Insight] {
        // Extract JSON from response (handle markdown code blocks)
        let jsonString = extractJSON(from: response)
        
        guard let data = jsonString.data(using: .utf8),
              let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            throw OpenRouterError.parsingError
        }
        
        var insights: [Insight] = []
        
        for json in jsonArray {
            guard let typeString = json["type"] as? String,
                  let insightType = InsightType(rawValue: typeString),
                  let title = json["title"] as? String,
                  let explanation = json["explanation"] as? String,
                  let severityString = json["severity"] as? String,
                  let severity = InsightSeverity(rawValue: severityString),
                  let categoryString = json["category"] as? String,
                  let category = InsightCategory(rawValue: categoryString),
                  let confidence = json["confidence"] as? Double else {
                continue
            }
            
            let relatedMetricsStrings = json["relatedMetrics"] as? [String] ?? []
            let relatedMetrics = relatedMetricsStrings.compactMap { HealthMetricType(rawValue: $0) }
            
            let insight = Insight(
                userId: userId,
                insightType: insightType,
                confidence: confidence,
                title: title,
                explanation: explanation,
                severity: severity,
                category: category,
                relatedMetrics: relatedMetrics,
                modelVersion: "openrouter-gemini-2.5-flash"
            )
            
            insights.append(insight)
        }
        
        return insights
    }
    
    private func parseActionPlanFromResponse(_ response: String, userId: String) throws -> ActionPlan {
        // Extract JSON from response
        let jsonString = extractJSON(from: response)
        
        guard let data = jsonString.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let title = json["title"] as? String,
              let itemsArray = json["items"] as? [[String: Any]] else {
            throw OpenRouterError.parsingError
        }
        
        let description = json["description"] as? String
        var items: [ActionItem] = []
        
        for itemJson in itemsArray {
            guard let itemTitle = itemJson["title"] as? String,
                  let actionTypeString = itemJson["actionType"] as? String,
                  let actionType = ActionType(rawValue: actionTypeString) else {
                continue
            }
            
            let itemDescription = itemJson["description"] as? String
            let duration = itemJson["duration"] as? Int
            let difficultyString = itemJson["difficulty"] as? String ?? "medium"
            let difficulty = ActionDifficulty(rawValue: difficultyString) ?? .medium
            let priorityString = itemJson["priority"] as? String ?? "medium"
            let priority = ActionPriority(rawValue: priorityString) ?? .medium
            let scheduledHour = itemJson["scheduledHour"] as? Int
            
            var scheduledTime: Date?
            if let hour = scheduledHour {
                scheduledTime = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date())
            }
            
            let item = ActionItem(
                title: itemTitle,
                description: itemDescription,
                actionType: actionType,
                scheduledTime: scheduledTime,
                duration: duration,
                difficulty: difficulty,
                priority: priority
            )
            
            items.append(item)
        }
        
        return ActionPlan(
            userId: userId,
            date: Date(),
            title: title,
            planDescription: description,
            items: items
        )
    }
    
    private func extractJSON(from response: String) -> String {
        // Remove markdown code blocks if present
        var cleaned = response.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if cleaned.hasPrefix("```json") {
            cleaned = cleaned.replacingOccurrences(of: "```json", with: "")
        }
        if cleaned.hasPrefix("```") {
            cleaned = cleaned.replacingOccurrences(of: "```", with: "")
        }
        if cleaned.hasSuffix("```") {
            cleaned = String(cleaned.dropLast(3))
        }
        
        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - OpenRouter Error

enum OpenRouterError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpError(statusCode: Int)
    case parsingError
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "OpenRouter API key is missing"
        case .invalidResponse:
            return "Invalid response from OpenRouter"
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        case .parsingError:
            return "Failed to parse OpenRouter response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

// MARK: - Mock Service (for testing without API key)

#if DEBUG
extension OpenRouterService {
    /// Generate mock insights for testing
    func generateMockInsights(userId: String) -> [Insight] {
        return [
            Insight(
                userId: userId,
                insightType: .stressDetected,
                confidence: 0.85,
                title: "Elevated Stress Detected",
                explanation: "Your HRV has decreased by 15% over the past 3 days, indicating increased stress levels. This correlates with reduced sleep quality.",
                severity: .warning,
                category: .stress,
                relatedMetrics: [.heartRateVariability, .sleepAnalysis],
                modelVersion: "mock-1.0"
            ),
            Insight(
                userId: userId,
                insightType: .poorSleep,
                confidence: 0.78,
                title: "Sleep Quality Below Average",
                explanation: "Your sleep efficiency has been below 75% for the past week. Consider establishing a consistent bedtime routine.",
                severity: .warning,
                category: .sleep,
                relatedMetrics: [.sleepAnalysis],
                modelVersion: "mock-1.0"
            ),
            Insight(
                userId: userId,
                insightType: .activityGoalMet,
                confidence: 0.92,
                title: "Activity Goal Achieved!",
                explanation: "Great job! You've consistently met your daily step goal for 7 days in a row.",
                severity: .success,
                category: .activity,
                relatedMetrics: [.steps],
                modelVersion: "mock-1.0"
            )
        ]
    }
    
    /// Generate mock action plan for testing
    func generateMockActionPlan(userId: String) -> ActionPlan {
        return ActionPlan.mock(userId: userId)
    }
}
#endif
