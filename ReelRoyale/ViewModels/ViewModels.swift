import Foundation
import SwiftUI
import Combine

// MARK: - AuthViewModel
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    private let dataService: DataServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(dataService: DataServiceProtocol = MockDataService.shared) {
        self.dataService = dataService
        
        dataService.currentUser
            .receive(on: RunLoop.main)
            .sink { [weak self] user in
                self?.currentUser = user
                self?.isAuthenticated = user != nil
            }
            .store(in: &cancellables)
    }
    
    func login() {
        dataService.login()
    }
    
    func logout() {
        dataService.logout()
    }
}

// MARK: - SpotsViewModel
class SpotsViewModel: ObservableObject {
    @Published var spots: [Spot] = []
    private let dataService: DataServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(dataService: DataServiceProtocol = MockDataService.shared) {
        self.dataService = dataService
        dataService.spots
            .receive(on: RunLoop.main)
            .assign(to: \.spots, on: self)
            .store(in: &cancellables)
    }
}

// MARK: - SpotDetailViewModel
class SpotDetailViewModel: ObservableObject {
    @Published var spot: Spot
    @Published var catches: [Catch] = []
    @Published var kingUser: User?
    @Published var weather: WeatherConditions?
    
    private let dataService: DataServiceProtocol
    private let weatherService: WeatherServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(spot: Spot, dataService: DataServiceProtocol = MockDataService.shared, weatherService: WeatherServiceProtocol = OpenMeteoWeatherService.shared) {
        self.spot = spot
        self.dataService = dataService
        self.weatherService = weatherService
        
        // Subscribe to data updates
        dataService.spots
            .map { spots in spots.first(where: { $0.id == spot.id }) ?? spot }
            .receive(on: RunLoop.main)
            .assign(to: \.spot, on: self)
            .store(in: &cancellables)
            
        dataService.catches
            .map { [weak self] _ in self?.dataService.getCatches(for: spot.id) ?? [] }
            .receive(on: RunLoop.main)
            .assign(to: \.catches, on: self)
            .store(in: &cancellables)
            
        // Update King User when spot changes
        $spot
            .sink { [weak self] updatedSpot in
                if let kingId = updatedSpot.currentKingUserId {
                    self?.kingUser = self?.dataService.getUser(id: kingId)
                } else {
                    self?.kingUser = nil
                }
            }
            .store(in: &cancellables)
            
        // Fetch Weather
        weatherService.getCurrentWeather(latitude: spot.latitude, longitude: spot.longitude)
            .sink(receiveCompletion: { _ in }, receiveValue: { [weak self] weather in
                self?.weather = weather
            })
            .store(in: &cancellables)
    }
}

// MARK: - LogCatchViewModel
class LogCatchViewModel: ObservableObject {
    @Published var selectedSpotId: String
    @Published var species: String = ""
    @Published var sizeValue: String = ""
    @Published var sizeUnit: String = "in"
    @Published var notes: String = ""
    @Published var isPublic: Bool = true
    @Published var hideExactLocation: Bool = false
    @Published var spots: [Spot] = []
    
    private let dataService: DataServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(preselectedSpotId: String?, dataService: DataServiceProtocol = MockDataService.shared) {
        self.dataService = dataService
        self.selectedSpotId = preselectedSpotId ?? ""
        
        dataService.spots
            .receive(on: RunLoop.main)
            .sink { [weak self] spots in
                self?.spots = spots
                if self?.selectedSpotId.isEmpty == true {
                    self?.selectedSpotId = spots.first?.id ?? ""
                }
            }
            .store(in: &cancellables)
    }
    
    func submitCatch(userId: String, completion: () -> Void) {
        guard let size = Double(sizeValue), !species.isEmpty else { return }
        
        let newCatch = Catch(
            id: UUID().uuidString,
            userId: userId,
            spotId: selectedSpotId,
            photoURL: "fish.fill", // Stub
            species: species,
            sizeValue: size,
            sizeUnit: sizeUnit,
            notes: notes,
            isPublic: isPublic,
            hideExactLocation: hideExactLocation,
            createdAt: Date()
        )
        
        dataService.addCatch(newCatch)
        completion()
    }
}

// MARK: - CommunityViewModel
class CommunityViewModel: ObservableObject {
    @Published var feedItems: [Catch] = []
    private let dataService: DataServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(dataService: DataServiceProtocol = MockDataService.shared) {
        self.dataService = dataService
        dataService.catches
            .map { allCatches in
                allCatches
                    .filter { $0.isPublic }
                    .sorted { $0.createdAt > $1.createdAt }
            }
            .receive(on: RunLoop.main)
            .assign(to: \.feedItems, on: self)
            .store(in: &cancellables)
    }
    
    func getUser(userId: String) -> User? {
        dataService.getUser(id: userId)
    }
    
    func getSpot(spotId: String) -> Spot? {
        dataService.getSpot(id: spotId)
    }
}

// MARK: - ProfileViewModel
class ProfileViewModel: ObservableObject {
    @Published var user: User
    @Published var myCatches: [Catch] = []
    @Published var kingSpots: [Spot] = []
    
    private let dataService: DataServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(user: User, dataService: DataServiceProtocol = MockDataService.shared) {
        self.user = user
        self.dataService = dataService
        
        dataService.catches
            .map { [weak self] _ in self?.dataService.getCatches(forUserId: user.id) ?? [] }
            .receive(on: RunLoop.main)
            .assign(to: \.myCatches, on: self)
            .store(in: &cancellables)
            
        dataService.spots
            .map { spots in spots.filter { $0.currentKingUserId == user.id } }
            .receive(on: RunLoop.main)
            .assign(to: \.kingSpots, on: self)
            .store(in: &cancellables)
    }
}

// MARK: - FishIDViewModel
class FishIDViewModel: ObservableObject {
    @Published var selectedImage: String? // Placeholder
    @Published var identifiedSpecies: String?
    @Published var isIdentifying = false
    
    func identifyFish() {
        isIdentifying = true
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.identifiedSpecies = "Largemouth Bass (98% Confidence)"
            self.isIdentifying = false
        }
    }
}
