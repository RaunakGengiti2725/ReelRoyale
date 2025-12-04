import SwiftUI

struct LogCatchView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject var viewModel: LogCatchViewModel
    
    init(preselectedSpotId: String?, dataService: DataServiceProtocol) {
        _viewModel = StateObject(wrappedValue: LogCatchViewModel(preselectedSpotId: preselectedSpotId, dataService: dataService))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Spot")) {
                    Picker("Select Spot", selection: $viewModel.selectedSpotId) {
                        ForEach(viewModel.spots) { spot in
                            Text(spot.name).tag(spot.id)
                        }
                    }
                }
                
                Section(header: Text("Catch Details")) {
                    TextField("Species (e.g. Bass)", text: $viewModel.species)
                    
                    HStack {
                        TextField("Size", text: $viewModel.sizeValue)
                            #if os(iOS)
                            .keyboardType(.decimalPad)
                            #endif
                        Picker("Unit", selection: $viewModel.sizeUnit) {
                            Text("in").tag("in")
                            Text("cm").tag("cm")
                            Text("lb").tag("lb")
                            Text("kg").tag("kg")
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    TextField("Notes", text: $viewModel.notes)
                }
                
                Section(header: Text("Photo")) {
                    Button(action: {
                        // Stub for photo picker
                    }) {
                        HStack {
                            Image(systemName: "camera.fill")
                            Text("Take Photo / Upload")
                        }
                    }
                }
                
                Section(header: Text("Privacy")) {
                    Toggle("Public", isOn: $viewModel.isPublic)
                    if viewModel.isPublic {
                        Toggle("Hide Exact Location", isOn: $viewModel.hideExactLocation)
                    }
                }
                
                Section {
                    Button(action: {
                        if let userId = authViewModel.currentUser?.id {
                            viewModel.submitCatch(userId: userId) {
                                presentationMode.wrappedValue.dismiss()
                            }
                        }
                    }) {
                        Text("Log Catch")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundColor(.blue)
                    }
                }
            }
            .navigationTitle("Log Catch")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}
