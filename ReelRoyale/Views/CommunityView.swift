import SwiftUI

struct CommunityView: View {
    @StateObject private var viewModel: CommunityViewModel
    
    init(dataService: DataServiceProtocol) {
        _viewModel = StateObject(wrappedValue: CommunityViewModel(dataService: dataService))
    }
    
    var body: some View {
        NavigationView {
            List(viewModel.feedItems) { catchItem in
                FeedItemView(catchItem: catchItem, viewModel: viewModel)
            }
            .listStyle(.plain)
            .navigationTitle("Community")
        }
    }
}

struct FeedItemView: View {
    let catchItem: Catch
    let viewModel: CommunityViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                if let user = viewModel.getUser(userId: catchItem.userId) {
                    Image(systemName: user.avatarURL ?? "person.circle")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                    VStack(alignment: .leading) {
                        Text(user.username)
                            .font(.headline)
                        if let spot = viewModel.getSpot(spotId: catchItem.spotId) {
                            Text(catchItem.hideExactLocation ? "Near \(spot.name)" : spot.name)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                Spacer()
                Text(catchItem.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Photo
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .aspectRatio(4/3, contentMode: .fit)
                .overlay(
                    Image(systemName: "fish.fill") // Placeholder
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding(40)
                        .foregroundColor(.gray)
                )
                .cornerRadius(12)
            
            // Details
            HStack {
                Text(catchItem.species)
                    .font(.title3)
                    .bold()
                Spacer()
                Text("\(String(format: "%.1f", catchItem.sizeValue)) \(catchItem.sizeUnit)")
                    .font(.headline)
                    .padding(6)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
            }
            
            // Actions
            HStack(spacing: 20) {
                Button(action: {}) {
                    Image(systemName: "heart")
                    Text("Like")
                }
                Button(action: {}) {
                    Image(systemName: "bubble.right")
                    Text("Comment")
                }
                Spacer()
            }
            .foregroundColor(.secondary)
            .font(.subheadline)
        }
        .padding(.vertical)
    }
}
