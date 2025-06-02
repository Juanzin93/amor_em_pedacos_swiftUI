import SwiftUI

struct UserListSection: View {
    @Binding var userSearch: String
    let filteredUsers: [User]
    @Binding var selectedUser: User?
    let loadUser: (User?) -> Void

    var body: some View {
        VStack {
            TextField("Search User", text: $userSearch)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.bottom)

            List(selection: $selectedUser) {
                ForEach(filteredUsers, id: \.id) { user in
                    Text(user.username)
                        .tag(user)
                }
            }
            .onChange(of: selectedUser) { newSelection in
                if let user = newSelection {
                    loadUser(user)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}
