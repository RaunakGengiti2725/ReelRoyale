import Foundation
import CoreLocation

// MARK: - User
struct User: Identifiable, Codable, Hashable {
    let id: String
    var username: String
    var avatarURL: String? // Placeholder for image name or URL
    var homeLocation: String?
    var createdAt: Date
}

// MARK: - Spot
struct Spot: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var latitude: Double
    var longitude: Double
    var type: SpotType
    var currentKingUserId: String?
    var currentBestCatchId: String?
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

enum SpotType: String, Codable, CaseIterable {
    case lake = "Lake"
    case river = "River"
    case pier = "Pier"
    case ocean = "Ocean"
    case pond = "Pond"
}

// MARK: - Catch
struct Catch: Identifiable, Codable, Hashable {
    let id: String
    let userId: String
    let spotId: String
    var photoURL: String? // Placeholder
    var species: String
    var sizeValue: Double
    var sizeUnit: String // "cm", "kg", "in", "lbs"
    var notes: String?
    var isPublic: Bool
    var hideExactLocation: Bool
    var createdAt: Date
}

// MARK: - Weather
struct WeatherConditions: Codable {
    var temperature: Double
    var condition: String // "Sunny", "Cloudy", etc.
    var pressure: Double
    var moonPhase: Double // 0.0 to 1.0
}

// MARK: - Regulations
struct RegulationInfo: Identifiable, Codable {
    let id: String
    let spotId: String
    let text: String
}
