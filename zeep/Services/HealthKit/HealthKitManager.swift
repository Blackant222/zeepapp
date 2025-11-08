//
//  HealthKitManager.swift
//  zeep
//
//  HealthKit Integration Manager
//  Handles all HealthKit permissions and data fetching
//

import Foundation
import HealthKit
import SwiftData

// MARK: - HealthKit Manager

@MainActor
class HealthKitManager: ObservableObject {
    // MARK: - Properties
    
    /// Singleton instance
    static let shared = HealthKitManager()
    
    /// HealthKit store
    private let healthStore = HKHealthStore()
    
    /// Published authorization status
    @Published var isAuthorized = false
    
    /// Published error state
    @Published var lastError: Error?
    
    // MARK: - Initialization
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    
    /// Check if HealthKit is available on this device
    var isHealthKitAvailable: Bool {
        return HKHealthStore.isHealthDataAvailable()
    }
    
    /// Request HealthKit permissions
    func requestAuthorization() async throws {
        guard isHealthKitAvailable else {
            throw HealthKitError.notAvailable
        }
        
        // Define types to read
        let typesToRead: Set<HKObjectType> = [
            // Quantity types
            HKQuantityType(.heartRate),
            HKQuantityType(.heartRateVariabilitySDNN),
            HKQuantityType(.restingHeartRate),
            HKQuantityType(.walkingHeartRateAverage),
            HKQuantityType(.stepCount),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.basalEnergyBurned),
            HKQuantityType(.appleExerciseTime),
            HKQuantityType(.appleStandTime),
            HKQuantityType(.flightsClimbed),
            HKQuantityType(.bodyMass),
            HKQuantityType(.height),
            HKQuantityType(.bodyMassIndex),
            HKQuantityType(.bodyFatPercentage),
            HKQuantityType(.bloodPressureSystolic),
            HKQuantityType(.bloodPressureDiastolic),
            HKQuantityType(.oxygenSaturation),
            HKQuantityType(.bodyTemperature),
            HKQuantityType(.respiratoryRate),
            HKQuantityType(.basalBodyTemperature),
            
            // Category types
            HKCategoryType(.sleepAnalysis),
            HKCategoryType(.menstrualFlow),
            HKCategoryType(.ovulationTestResult),
            HKCategoryType(.cervicalMucusQuality),
            HKCategoryType(.sexualActivity),
            
            // Workout type
            HKWorkoutType.workoutType()
        ]
        
        // Request authorization
        try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
        
        // Update authorization status
        checkAuthorizationStatus()
    }
    
    /// Check current authorization status
    private func checkAuthorizationStatus() {
        // Check a few key types
        let heartRateType = HKQuantityType(.heartRate)
        let status = healthStore.authorizationStatus(for: heartRateType)
        
        isAuthorized = (status == .sharingAuthorized)
    }
    
    // MARK: - Data Fetching
    
    /// Fetch health samples for a specific metric type
    /// - Parameters:
    ///   - metricType: Type of metric to fetch
    ///   - startDate: Start of time range
    ///   - endDate: End of time range
    ///   - limit: Maximum number of samples (nil for all)
    /// - Returns: Array of health samples
    func fetchSamples(
        for metricType: HealthMetricType,
        startDate: Date,
        endDate: Date,
        limit: Int? = nil
    ) async throws -> [HealthSample] {
        guard isAuthorized else {
            throw HealthKitError.notAuthorized
        }
        
        // Handle quantity types
        if let quantityTypeId = metricType.healthKitIdentifier {
            let quantityType = HKQuantityType(quantityTypeId)
            return try await fetchQuantitySamples(
                type: quantityType,
                metricType: metricType,
                startDate: startDate,
                endDate: endDate,
                limit: limit
            )
        }
        
        // Handle category types
        if let categoryTypeId = metricType.healthKitCategoryIdentifier {
            let categoryType = HKCategoryType(categoryTypeId)
            return try await fetchCategorySamples(
                type: categoryType,
                metricType: metricType,
                startDate: startDate,
                endDate: endDate,
                limit: limit
            )
        }
        
        throw HealthKitError.unsupportedType
    }
    
    /// Fetch latest sample for a metric type
    func fetchLatestSample(for metricType: HealthMetricType) async throws -> HealthSample? {
        let endDate = Date()
        let startDate = endDate.addingTimeInterval(-86400 * 7) // Last 7 days
        
        let samples = try await fetchSamples(
            for: metricType,
            startDate: startDate,
            endDate: endDate,
            limit: 1
        )
        
        return samples.first
    }
    
    /// Fetch all samples within a date range
    func fetchAllSamples(startDate: Date, endDate: Date) async throws -> [HealthSample] {
        guard isAuthorized else {
            throw HealthKitError.notAuthorized
        }
        
        var allSamples: [HealthSample] = []
        
        // Fetch samples for all supported metric types
        let metricTypes: [HealthMetricType] = [
            .heartRate,
            .heartRateVariability,
            .steps,
            .sleepAnalysis,
            .activeEnergyBurned,
            .restingHeartRate
        ]
        
        for metricType in metricTypes {
            do {
                let samples = try await fetchSamples(
                    for: metricType,
                    startDate: startDate,
                    endDate: endDate
                )
                allSamples.append(contentsOf: samples)
            } catch {
                // Skip this metric type if there's an error
                continue
            }
        }
        
        return allSamples
    }
    
    // MARK: - Private Methods - Quantity Samples
    
    private func fetchQuantitySamples(
        type: HKQuantityType,
        metricType: HealthMetricType,
        startDate: Date,
        endDate: Date,
        limit: Int?
    ) async throws -> [HealthSample] {
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: endDate,
            options: .strictStartDate
        )
        
        let sortDescriptor = NSSortDescriptor(
            key: HKSampleSortIdentifierEndDate,
            ascending: false
        )
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: limit ?? HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { [weak self] _, samples, error in
                guard let self = self else {
                    continuation.resume(returning: [])
                    return
                }
                
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let quantitySamples = samples as? [HKQuantitySample] else {
                    continuation.resume(returning: [])
                    return
                }
                
                Task { @MainActor in
                    let healthSamples = quantitySamples.map { sample in
                        self.convertToHealthSample(
                            quantitySample: sample,
                            metricType: metricType
                        )
                    }
                    continuation.resume(returning: healthSamples)
                }
            }
            
            healthStore.execute(query)
        }
    }
    
    private func convertToHealthSample(
        quantitySample: HKQuantitySample,
        metricType: HealthMetricType
    ) -> HealthSample {
        let unit = getUnit(for: metricType)
        let value = quantitySample.quantity.doubleValue(for: unit)
        
        return HealthSample(
            userId: AuthService.shared.currentUser?.id ?? "unknown_user",
            metricType: metricType,
            startTime: quantitySample.startDate,
            endTime: quantitySample.endDate,
            value: value,
            unit: metricType.unit,
            source: quantitySample.sourceRevision.source.name,
            device: quantitySample.device?.name
        )
    }
    
    // MARK: - Private Methods - Category Samples
    
    private func fetchCategorySamples(
        type: HKCategoryType,
        metricType: HealthMetricType,
        startDate: Date,
        endDate: Date,
        limit: Int?
    ) async throws -> [HealthSample] {
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: endDate,
            options: .strictStartDate
        )
        
        let sortDescriptor = NSSortDescriptor(
            key: HKSampleSortIdentifierEndDate,
            ascending: false
        )
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: limit ?? HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { [weak self] _, samples, error in
                guard let self = self else {
                    continuation.resume(returning: [])
                    return
                }
                
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let categorySamples = samples as? [HKCategorySample] else {
                    continuation.resume(returning: [])
                    return
                }
                
                Task { @MainActor in
                    let healthSamples = categorySamples.map { sample in
                        self.convertToHealthSample(
                            categorySample: sample,
                            metricType: metricType
                        )
                    }
                    continuation.resume(returning: healthSamples)
                }
            }
            
            healthStore.execute(query)
        }
    }
    
    private func convertToHealthSample(
        categorySample: HKCategorySample,
        metricType: HealthMetricType
    ) -> HealthSample {
        return HealthSample(
            userId: AuthService.shared.currentUser?.id ?? "unknown_user",
            metricType: metricType,
            startTime: categorySample.startDate,
            endTime: categorySample.endDate,
            value: Double(categorySample.value),
            unit: metricType.unit,
            source: categorySample.sourceRevision.source.name,
            device: categorySample.device?.name
        )
    }
    
    // MARK: - Helper Methods
    
    private func getUnit(for metricType: HealthMetricType) -> HKUnit {
        switch metricType {
        case .heartRate, .restingHeartRate, .walkingHeartRateAverage:
            return HKUnit.count().unitDivided(by: .minute())
        case .heartRateVariability:
            return .secondUnit(with: .milli)
        case .steps:
            return .count()
        case .distance:
            return .meter()
        case .activeEnergyBurned, .basalEnergyBurned:
            return .kilocalorie()
        case .exerciseTime, .standTime:
            return .minute()
        case .flightsClimbed:
            return .count()
        case .bodyMass:
            return .gramUnit(with: .kilo)
        case .height:
            return .meterUnit(with: .centi)
        case .bodyMassIndex:
            return .count()
        case .bodyFatPercentage:
            return .percent()
        case .bloodPressureSystolic, .bloodPressureDiastolic:
            return .millimeterOfMercury()
        case .oxygenSaturation:
            return .percent()
        case .bodyTemperature, .basalBodyTemperature:
            return .degreeCelsius()
        case .respiratoryRate:
            return .count().unitDivided(by: .minute())
        default:
            return .count()
        }
    }
    
    // MARK: - Background Delivery
    
    /// Enable background delivery for a metric type
    func enableBackgroundDelivery(for metricType: HealthMetricType) async throws {
        guard let quantityTypeId = metricType.healthKitIdentifier else { return }
        
        let type = HKQuantityType(quantityTypeId)
        
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            healthStore.enableBackgroundDelivery(
                for: type,
                frequency: .hourly
            ) { success, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
    
    /// Disable background delivery for a metric type
    func disableBackgroundDelivery(for metricType: HealthMetricType) async throws {
        guard let quantityTypeId = metricType.healthKitIdentifier else { return }
        
        let type = HKQuantityType(quantityTypeId)
        
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            healthStore.disableBackgroundDelivery(for: type) { success, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
}

// MARK: - HealthKit Error

enum HealthKitError: LocalizedError {
    case notAvailable
    case notAuthorized
    case unsupportedType
    case fetchFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device"
        case .notAuthorized:
            return "HealthKit access not authorized"
        case .unsupportedType:
            return "Unsupported health metric type"
        case .fetchFailed(let error):
            return "Failed to fetch health data: \(error.localizedDescription)"
        }
    }
}

// MARK: - Mock Manager (for testing)

#if DEBUG
extension HealthKitManager {
    /// Generate mock health samples for testing
    func generateMockSamples(
        for metricType: HealthMetricType,
        count: Int = 24,
        userId: String = "test_user"
    ) -> [HealthSample] {
        return HealthSample.mockSamples(
            count: count,
            metricType: metricType,
            userId: userId
        )
    }
}
#endif
