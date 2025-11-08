//
//  HealthSample.swift
//  zeep
//
//  SwiftData Model for Health Samples
//  Stores raw HealthKit data locally
//

import Foundation
import SwiftData

// MARK: - Health Sample Model

@Model
final class HealthSample {
    // MARK: - Properties
    
    /// Unique identifier
    var id: UUID
    
    /// User identifier (for multi-user support)
    var userId: String
    
    /// Type of health metric
    var metricType: String
    
    /// Start time of the sample
    var startTime: Date
    
    /// End time of the sample
    var endTime: Date
    
    /// Numeric value of the sample
    var value: Double
    
    /// Unit of measurement
    var unit: String
    
    /// Source of the data (e.g., "Apple Watch", "iPhone")
    var source: String
    
    /// Device information
    var device: String?
    
    /// Whether this sample has been uploaded to server
    var uploadedToServer: Bool
    
    /// Metadata as JSON string
    var metadata: String?
    
    /// Creation timestamp
    var createdAt: Date
    
    /// Last modified timestamp
    var modifiedAt: Date
    
    // MARK: - Computed Properties
    
    /// Duration of the sample in seconds
    var duration: TimeInterval {
        return endTime.timeIntervalSince(startTime)
    }
    
    /// Metric type enum
    var metricTypeEnum: HealthMetricType? {
        return HealthMetricType(rawValue: metricType)
    }
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        userId: String,
        metricType: HealthMetricType,
        startTime: Date,
        endTime: Date,
        value: Double,
        unit: String,
        source: String,
        device: String? = nil,
        uploadedToServer: Bool = false,
        metadata: String? = nil
    ) {
        self.id = id
        self.userId = userId
        self.metricType = metricType.rawValue
        self.startTime = startTime
        self.endTime = endTime
        self.value = value
        self.unit = unit
        self.source = source
        self.device = device
        self.uploadedToServer = uploadedToServer
        self.metadata = metadata
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
    
    // MARK: - Helper Methods
    
    /// Mark sample as uploaded
    func markAsUploaded() {
        uploadedToServer = true
        modifiedAt = Date()
    }
    
    /// Get formatted value for display
    func formattedValue(usePersianNumerals: Bool = true) -> String {
        guard let metricType = metricTypeEnum else {
            return String(format: "%.1f", value)
        }
        return metricType.formatValue(value, usePersianNumerals: usePersianNumerals)
    }
    
    /// Get display name
    func displayName(usePersian: Bool = true) -> String {
        guard let metricType = metricTypeEnum else {
            return metricType
        }
        return usePersian ? metricType.persianName : metricType.displayName
    }
}

// MARK: - Query Extensions

extension HealthSample {
    /// Get samples for a specific metric type
    static func samplesForMetric(
        _ metricType: HealthMetricType,
        userId: String,
        startDate: Date,
        endDate: Date
    ) -> [HealthSample] {
        // This will be used with SwiftData @Query
        // Implementation will be in the view models
        return []
    }
    
    /// Get latest sample for a metric type
    static func latestSample(
        for metricType: HealthMetricType,
        userId: String
    ) -> HealthSample? {
        // This will be used with SwiftData @Query
        return nil
    }
    
    /// Get samples that haven't been uploaded
    static func unuploadedSamples(userId: String) -> [HealthSample] {
        // This will be used with SwiftData @Query
        return []
    }
}

// MARK: - Statistics Extensions

extension HealthSample {
    /// Calculate average value for a set of samples
    static func average(samples: [HealthSample]) -> Double? {
        guard !samples.isEmpty else { return nil }
        let sum = samples.reduce(0.0) { $0 + $1.value }
        return sum / Double(samples.count)
    }
    
    /// Calculate minimum value
    static func minimum(samples: [HealthSample]) -> Double? {
        return samples.map { $0.value }.min()
    }
    
    /// Calculate maximum value
    static func maximum(samples: [HealthSample]) -> Double? {
        return samples.map { $0.value }.max()
    }
    
    /// Calculate sum of values
    static func sum(samples: [HealthSample]) -> Double {
        return samples.reduce(0.0) { $0 + $1.value }
    }
    
    /// Calculate standard deviation
    static func standardDeviation(samples: [HealthSample]) -> Double? {
        guard let avg = average(samples: samples), samples.count > 1 else { return nil }
        
        let variance = samples.reduce(0.0) { sum, sample in
            let diff = sample.value - avg
            return sum + (diff * diff)
        } / Double(samples.count - 1)
        
        return sqrt(variance)
    }
}

// MARK: - Sample Builder (for testing)

#if DEBUG
extension HealthSample {
    /// Create a mock sample for testing
    static func mock(
        metricType: HealthMetricType = .heartRate,
        value: Double = 72.0,
        startTime: Date = Date(),
        userId: String = "test_user"
    ) -> HealthSample {
        return HealthSample(
            userId: userId,
            metricType: metricType,
            startTime: startTime,
            endTime: startTime.addingTimeInterval(60),
            value: value,
            unit: metricType.unit,
            source: "Mock Data",
            device: "iPhone Simulator"
        )
    }
    
    /// Create multiple mock samples
    static func mockSamples(
        count: Int = 10,
        metricType: HealthMetricType = .heartRate,
        baseValue: Double = 72.0,
        variance: Double = 10.0,
        startDate: Date = Date().addingTimeInterval(-3600 * 24),
        userId: String = "test_user"
    ) -> [HealthSample] {
        var samples: [HealthSample] = []
        let interval: TimeInterval = 3600 // 1 hour between samples
        
        for i in 0..<count {
            let time = startDate.addingTimeInterval(interval * Double(i))
            let randomVariance = Double.random(in: -variance...variance)
            let value = baseValue + randomVariance
            
            samples.append(
                HealthSample(
                    userId: userId,
                    metricType: metricType,
                    startTime: time,
                    endTime: time.addingTimeInterval(60),
                    value: value,
                    unit: metricType.unit,
                    source: "Mock Data",
                    device: "iPhone Simulator"
                )
            )
        }
        
        return samples
    }
}
#endif
