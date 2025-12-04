import SwiftUI

struct MainTabView: View {
    @Environment(\.dataService) var dataService
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        TabView {
            SpotsView(dataService: dataService)
                .tabItem {
                    Label("Spots", systemImage: "map.fill")
                }
            
            CommunityView(dataService: dataService)
                .tabItem {
                    Label("Community", systemImage: "person.3.fill")
                }
            
            if let user = authViewModel.currentUser {
                ProfileView(user: user, dataService: dataService)
                    .tabItem {
                        Label("Profile", systemImage: "person.crop.circle")
                    }
            }
            
            MoreView()
                .tabItem {
                    Label("More", systemImage: "ellipsis.circle")
                }
        }
    }
}

struct MoreView: View {
    var body: some View {
        NavigationView {
            List {
                NavigationLink(destination: FishIDView()) {
                    Label("Fish ID", systemImage: "camera.viewfinder")
                }
                NavigationLink(destination: RegulationsView()) {
                    Label("Regulations", systemImage: "book.closed")
                }
            }
            .navigationTitle("More")
        }
    }
}
