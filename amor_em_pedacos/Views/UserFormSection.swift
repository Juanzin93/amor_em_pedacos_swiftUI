import SwiftUI

struct UserFormSection: View {
    @Binding var firstName: String
    @Binding var lastName: String
    @Binding var username: String
    @Binding var password: String
    @Binding var selectedRole: String
    @Binding var selectedSector: String
    @Binding var salary: String

    @State private var roles: [String] = {
        var dbRoles = DatabaseManager.shared.getAllRoles() // Returns [String]
        dbRoles.append("Add New Role")
        return dbRoles
    }()
    @State private var showingAddRoleSheet = false
    @State private var sectors: [String] = {
        var dbSectors = DatabaseManager.shared.getAllSectors() // Returns [String]
        dbSectors.append("Add New Sector")
        return dbSectors
    }()
    @State private var showingAddSectorSheet = false
    let addUser: () -> Void
    let editUser: () -> Void
    let removeUser: () -> Void
    let selectedUser: User?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Group {
                TextField("First Name", text: $firstName)
                TextField("Last Name", text: $lastName)
                TextField("Username", text: $username)
                SecureField("Password", text: $password)

                Picker("Role", selection: $selectedRole) {
                    ForEach(roles, id: \.self) { role in
                        Text(role).tag(role)
                    }
                }
                .onChange(of: selectedRole) { newValue in
                    if newValue == "Add New Role" {
                        showingAddRoleSheet = true
                        selectedRole = "" // Reset so the user can select something else later
                    }
                }

                Picker("Sector", selection: $selectedSector) {
                    ForEach(sectors, id: \.self) { Text($0) }
                }
                .onChange(of: selectedSector) { newValue in
                    if newValue == "Add New Sector" {
                        showingAddSectorSheet = true
                        selectedSector = "" // Reset so the user can select something else later
                    }
                }

                TextField("Salary", text: $salary)
            }
            .textFieldStyle(RoundedBorderTextFieldStyle())

            HStack {
                Button("Add", action: addUser)
                Button("Edit", action: editUser).disabled(selectedUser == nil)
                Button("Remove", action: removeUser).disabled(selectedUser == nil)
            }
            .padding(.top)
        }
        .sheet(isPresented: $showingAddRoleSheet) {
            AddRoleSheetView { newRole in
                DatabaseManager.shared.addRole(newRole)
                roles = DatabaseManager.shared.getAllRoles() + ["Add New Role"]
                selectedRole = newRole
            }
        }
        .sheet(isPresented: $showingAddSectorSheet) {
            AddSectorSheetView { newSector in
                DatabaseManager.shared.addSector(newSector)
                sectors = DatabaseManager.shared.getAllSectors() + ["Add New Sector"]
                selectedSector = newSector
            }
        }
    }
}
