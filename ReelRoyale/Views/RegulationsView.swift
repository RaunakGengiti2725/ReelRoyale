import SwiftUI

struct RegulationsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Fishing Regulations")
                    .font(.largeTitle)
                    .bold()
                
                Text("General Rules")
                    .font(.title2)
                    .bold()
                
                Text("1. Always carry a valid fishing license.\n2. Respect catch limits and size restrictions.\n3. Catch and release is encouraged for native species.")
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)
                
                Text("Local Restrictions")
                    .font(.title2)
                    .bold()
                
                Text("Specific rules for current location would appear here.")
                    .font(.body)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding()
        }
    }
}
