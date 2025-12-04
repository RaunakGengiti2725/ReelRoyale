import SwiftUI

struct SpotDetailView: View {
    @StateObject var viewModel: SpotDetailViewModel
    @State private var showingLogCatch = false
    @Environment(\.dataService) var dataService
    
    init(spot: Spot, dataService: DataServiceProtocol) {
        _viewModel = StateObject(wrappedValue: SpotDetailViewModel(spot: spot, dataService: dataService))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading) {
                    Text(viewModel.spot.name)
                        .font(.largeTitle)
                        .bold()
                    Text(viewModel.spot.type.rawValue)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // Current King
                if let king = viewModel.kingUser {
                    HStack {
                        Image(systemName: king.avatarURL ?? "person.circle")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading) {
                            Text("Current King")
                                .font(.caption)
                                .textCase(.uppercase)
                                .foregroundColor(.secondary)
                            Text(king.username)
                                .font(.title2)
                                .bold()
                        }
                        Spacer()
                        Image(systemName: "crown.fill")
                            .resizable()
                            .frame(width: 40, height: 40)
                            .foregroundColor(.yellow)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(12)
                    .padding(.horizontal)
                } else {
                    Text("No King yet. Be the first!")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
                
                // Weather Stub
                if let weather = viewModel.weather {
                    HStack {
                        WeatherItem(icon: "thermometer", value: "\(weather.temperature)°")
                        Spacer()
                        WeatherItem(icon: "cloud.sun.fill", value: weather.condition)
                        Spacer()
                        WeatherItem(icon: "barometer", value: "\(Int(weather.pressure)) hPa")
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                } else {
                    ProgressView("Loading Weather...")
                        .padding()
                }
                
                // Actions
                HStack {
                    Button(action: { showingLogCatch = true }) {
                        Text("Log a Catch")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    
                    NavigationLink(destination: RegulationsView()) {
                        Text("Regulations")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                
                // Leaderboard
                VStack(alignment: .leading) {
                    Text("Leaderboard")
                        .font(.title2)
                        .bold()
                        .padding(.horizontal)
                    
                    ForEach(viewModel.catches) { catchItem in
                        CatchRow(catchItem: catchItem)
                    }
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showingLogCatch) {
            LogCatchView(preselectedSpotId: viewModel.spot.id, dataService: dataService)
        }
    }
}

struct WeatherItem: View {
    let icon: String
    let value: String
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.title2)
            Text(value)
                .font(.caption)
                .bold()
        }
    }
}

struct CatchRow: View {
    let catchItem: Catch
    
    var body: some View {
        HStack {
            Image(systemName: "fish.fill") // Placeholder
                .resizable()
                .frame(width: 40, height: 40)
                .padding(4)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(8)
            
            VStack(alignment: .leading) {
                Text(catchItem.species)
                    .font(.headline)
                Text("\(String(format: "%.1f", catchItem.sizeValue)) \(catchItem.sizeUnit)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // In a real app, resolve userId to username
            Text(catchItem.createdAt, style: .date)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}
