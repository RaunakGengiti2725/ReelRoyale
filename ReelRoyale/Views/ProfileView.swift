import SwiftUI

struct ProfileView: View {
    @StateObject var viewModel: ProfileViewModel
    
    init(user: User, dataService: DataServiceProtocol) {
        _viewModel = StateObject(wrappedValue: ProfileViewModel(user: user, dataService: dataService))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack {
                        Image(systemName: viewModel.user.avatarURL ?? "person.circle.fill")
                            .resizable()
                            .frame(width: 100, height: 100)
                            .foregroundColor(.blue)
                            .clipShape(Circle())
                        
                        Text(viewModel.user.username)
                            .font(.title)
                            .bold()
                        
                        if let location = viewModel.user.homeLocation {
                            Text(location)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    
                    // Stats
                    HStack(spacing: 40) {
                        VStack {
                            Text("\(viewModel.myCatches.count)")
                                .font(.title2)
                                .bold()
                            Text("Catches")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        VStack {
                            Text("\(viewModel.kingSpots.count)")
                                .font(.title2)
                                .bold()
                            Text("Crowns")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(12)
                    
                    // King Spots
                    if !viewModel.kingSpots.isEmpty {
                        VStack(alignment: .leading) {
                            Text("Reigning King At")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack {
                                    ForEach(viewModel.kingSpots) { spot in
                                        VStack {
                                            Image(systemName: "crown.fill")
                                                .foregroundColor(.yellow)
                                            Text(spot.name)
                                                .font(.caption)
                                                .lineLimit(1)
                                        }
                                        .padding()
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(10)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    // Logbook
                    VStack(alignment: .leading) {
                        Text("Catch Logbook")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ForEach(viewModel.myCatches) { catchItem in
                            NavigationLink(destination: Text("Catch Detail Stub")) {
                                CatchRow(catchItem: catchItem)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Settings") {}
                }
            }
        }
    }
}
