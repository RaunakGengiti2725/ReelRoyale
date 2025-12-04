import SwiftUI
import MapKit

struct SpotsView: View {
    @StateObject private var viewModel: SpotsViewModel
    @State private var isShowingMap = true
    
    // Default region
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 2.0, longitudeDelta: 2.0)
    )
    
    init(dataService: DataServiceProtocol) {
        _viewModel = StateObject(wrappedValue: SpotsViewModel(dataService: dataService))
    }
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                if isShowingMap {
                    MapView(spots: viewModel.spots, region: $region)
                } else {
                    ListView(spots: viewModel.spots)
                }
                
                // Toggle Button
                Button(action: {
                    withAnimation {
                        isShowingMap.toggle()
                    }
                }) {
                    HStack {
                        Image(systemName: isShowingMap ? "list.bullet" : "map")
                        Text(isShowingMap ? "List" : "Map")
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(25)
                    .shadow(radius: 5)
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Fishing Spots")
        }
    }
}

struct MapView: View {
    let spots: [Spot]
    @Binding var region: MKCoordinateRegion
    @Environment(\.dataService) var dataService
    
    var body: some View {
        Map(coordinateRegion: $region, annotationItems: spots) { spot in
            MapAnnotation(coordinate: spot.coordinate) {
                NavigationLink(destination: SpotDetailView(spot: spot, dataService: dataService)) {
                    VStack {
                        Image(systemName: "mappin.circle.fill")
                            .resizable()
                            .foregroundColor(.red)
                            .frame(width: 30, height: 30)
                            .background(Color.white.clipShape(Circle()))
                        Text(spot.name)
                            .font(.caption)
                            .padding(4)
                            .background(Color.white.opacity(0.8))
                            .cornerRadius(4)
                    }
                }
            }
        }
    }
}

struct ListView: View {
    let spots: [Spot]
    @Environment(\.dataService) var dataService
    
    var body: some View {
        List(spots) { spot in
            NavigationLink(destination: SpotDetailView(spot: spot, dataService: dataService)) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(spot.name)
                            .font(.headline)
                        Text(spot.type.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if spot.currentKingUserId != nil {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                    }
                }
            }
        }
    }
}
