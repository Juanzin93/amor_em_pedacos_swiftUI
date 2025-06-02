import SwiftUI

struct AddDistributorSheetView: View {
    @State private var newDistributorName: String = ""
    @Environment(\.presentationMode) var presentationMode

    var onAdd: (String) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Add New Distributor")
                .font(.title2)

            TextField("Distributor Name", text: $newDistributorName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            HStack {
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Spacer()

                Button("Save") {
                    guard !newDistributorName.isEmpty else { return }
                    onAdd(newDistributorName)
                    presentationMode.wrappedValue.dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal)
        }
        .padding()
        .frame(width: 300)
    }
}
