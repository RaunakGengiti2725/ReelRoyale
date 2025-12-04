import SwiftUI
import FirebaseCore

@main
struct ReelRoyaleApp: App {
    @StateObject private var authViewModel: AuthViewModel
    private let dataService: DataServiceProtocol
    
    init() {
        // Check if GoogleService-Info.plist exists
        if Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
            let service = FirebaseDataService.shared
            self.dataService = service
            _authViewModel = StateObject(wrappedValue: AuthViewModel(dataService: service))
        } else {
            print("WARNING: GoogleService-Info.plist not found. Using Mock Data.")
            let service = MockDataService.shared
            self.dataService = service
            _authViewModel = StateObject(wrappedValue: AuthViewModel(dataService: service))
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environment(\.dataService, dataService)
        }
    }
}

// Environment Key for DataService
private struct DataServiceKey: EnvironmentKey {
    static let defaultValue: DataServiceProtocol = MockDataService.shared
}

extension EnvironmentValues {
    var dataService: DataServiceProtocol {
        get { self[DataServiceKey.self] }
        set { self[DataServiceKey.self] = newValue }
    }
}
