import SwiftUI

struct ManageUsersView: View {
    @Binding var firstName: String
    @Binding var lastName: String
    @Binding var username: String
    @Binding var password: String
    
    @Binding var selectedRole: String
    @Binding var selectedSector: String
    @Binding var salary: String
    @Binding var userList: [User]
    @Binding var selectedUser: User?
    @Binding var userSearch: String

    let roles: [String]
    let sectors: [String]

    let addUser: () -> Void
    let editUser: () -> Void
    let removeUser: () -> Void
    let loadUser: (User?) -> Void

    var filteredUsers: [User] {
        if userSearch.isEmpty { return userList }
        return userList.filter { $0.username.localizedCaseInsensitiveContains(userSearch) }
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Manage Users")
                .font(.title)
                .padding(.horizontal)

            HStack(alignment: .top) {
                UserFormSection(
                    firstName: $firstName,
                    lastName: $lastName,
                    username: $username,
                    password: $password,
                    selectedRole: $selectedRole,
                    selectedSector: $selectedSector,
                    salary: $salary,
                    addUser: addUser,
                    editUser: editUser,
                    removeUser: removeUser,
                    selectedUser: selectedUser
                )
                .frame(maxWidth: 300)
                .padding()

                UserListSection(
                    userSearch: $userSearch,
                    filteredUsers: filteredUsers,
                    selectedUser: $selectedUser,
                    loadUser: loadUser
                )
                .padding()
            }
        }
    }
}
