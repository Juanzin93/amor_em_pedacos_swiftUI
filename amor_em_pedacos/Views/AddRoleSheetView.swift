import SwiftUI

struct AddRoleSheetView: View {
    @State private var newRoleName: String = ""
    @Environment(\.presentationMode) var presentationMode

    var onAdd: (String) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Add New Role")
                .font(.title2)

            TextField("Role Name", text: $newRoleName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            HStack {
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button("Save") {
                    guard !newRoleName.isEmpty else { return }
                    onAdd(newRoleName)
                    presentationMode.wrappedValue.dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 300)
    }
}
