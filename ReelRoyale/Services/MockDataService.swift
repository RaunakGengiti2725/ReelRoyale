import Foundation
import Combine

class MockDataService: ObservableObject, DataServiceProtocol {
    static let shared = MockDataService()
    
    @Published var _users: [User] = []
    @Published var _spots: [Spot] = []
    @Published var _catches: [Catch] = []
    @Published var _currentUser: User?
    
    var users: AnyPublisher<[User], Never> { $_users.eraseToAnyPublisher() }
    var spots: AnyPublisher<[Spot], Never> { $_spots.eraseToAnyPublisher() }
    var catches: AnyPublisher<[Catch], Never> { $_catches.eraseToAnyPublisher() }
    var currentUser: AnyPublisher<User?, Never> { $_currentUser.eraseToAnyPublisher() }
    
    private init() {
        seedData()
    }
    
    func login() {
        if let user = _users.first {
            _currentUser = user
        }
    }
    
    func logout() {
        _currentUser = nil
    }
    
    // MARK: - Seeding
    private func seedData() {
        // Users
        let user1 = User(id: "u1", username: "AnglerAce", avatarURL: "person.crop.circle", homeLocation: "San Francisco", createdAt: Date())
        let user2 = User(id: "u2", username: "RiverRat", avatarURL: "person.crop.circle.fill", homeLocation: "Sacramento", createdAt: Date())
        let user3 = User(id: "u3", username: "LakeLegend", avatarURL: "person.fill", homeLocation: "Tahoe", createdAt: Date())
        
        _users = [user1, user2, user3]
        _currentUser = user1
        
        // Spots
        let spot1 = Spot(id: "s1", name: "Lake Merced", latitude: 37.7219, longitude: -122.4925, type: .lake, currentKingUserId: nil, currentBestCatchId: nil)
        let spot2 = Spot(id: "s2", name: "Pacifica Pier", latitude: 37.6321, longitude: -122.4920, type: .pier, currentKingUserId: nil, currentBestCatchId: nil)
        let spot3 = Spot(id: "s3", name: "Sacramento River", latitude: 38.5816, longitude: -121.4944, type: .river, currentKingUserId: nil, currentBestCatchId: nil)
        
        _spots = [spot1, spot2, spot3]
        
        // Catches
        // Pre-populate some catches
        let catch1 = Catch(id: "c1", userId: "u2", spotId: "s1", photoURL: "fish.fill", species: "Trout", sizeValue: 12.5, sizeUnit: "in", notes: "Nice morning catch", isPublic: true, hideExactLocation: false, createdAt: Date().addingTimeInterval(-86400))
        
        addCatch(catch1)
    }
    
    // MARK: - Actions
    
    func addCatch(_ newCatch: Catch) {
        _catches.append(newCatch)
        updateSpotRanking(for: newCatch)
    }
    
    private func updateSpotRanking(for newCatch: Catch) {
        guard let spotIndex = _spots.firstIndex(where: { $0.id == newCatch.spotId }) else { return }
        var spot = _spots[spotIndex]
        
        // Simple logic: if new catch is bigger than current best, update king
        // In a real app, we'd query the max size for this spot
        
        let currentBestId = spot.currentBestCatchId
        let currentBestCatch = _catches.first(where: { $0.id == currentBestId })
        
        if let currentBest = currentBestCatch {
            if newCatch.sizeValue > currentBest.sizeValue {
                // New King!
                spot.currentBestCatchId = newCatch.id
                spot.currentKingUserId = newCatch.userId
            }
        } else {
            // First catch for this spot
            spot.currentBestCatchId = newCatch.id
            spot.currentKingUserId = newCatch.userId
        }
        
        _spots[spotIndex] = spot
    }
    
    func getCatches(for spotId: String) -> [Catch] {
        _catches.filter { $0.spotId == spotId }.sorted { $0.sizeValue > $1.sizeValue }
    }
    
    func getUser(id: String) -> User? {
        _users.first(where: { $0.id == id })
    }
    
    func getSpot(id: String) -> Spot? {
        _spots.first(where: { $0.id == id })
    }
    
    func getCatches(forUserId userId: String) -> [Catch] {
        _catches.filter { $0.userId == userId }.sorted { $0.createdAt > $1.createdAt }
    }
}
