import SwiftUI

struct FishIDView: View {
    @StateObject private var viewModel = FishIDViewModel()
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Fish ID")
                .font(.largeTitle)
                .bold()
            
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(height: 300)
                .overlay(
                    VStack {
                        Image(systemName: "camera")
                            .font(.largeTitle)
                        Text("Tap to select photo")
                    }
                    .foregroundColor(.secondary)
                )
                .cornerRadius(12)
                .onTapGesture {
                    viewModel.identifyFish()
                }
            
            if viewModel.isIdentifying {
                ProgressView("Analyzing...")
            } else if let result = viewModel.identifiedSpecies {
                VStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.largeTitle)
                    Text(result)
                        .font(.title2)
                        .bold()
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            }
            
            Spacer()
        }
        .padding()
    }
}
