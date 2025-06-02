import SwiftUI

struct AddSectorSheetView: View {
    @State private var newSectorName: String = ""
    @Environment(\.presentationMode) var presentationMode

    var onAdd: (String) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Add New Sector")
                .font(.title2)

            TextField("Sector Name", text: $newSectorName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            HStack {
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button("Save") {
                    guard !newSectorName.isEmpty else { return }
                    onAdd(newSectorName)
                    presentationMode.wrappedValue.dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 300)
    }
}
