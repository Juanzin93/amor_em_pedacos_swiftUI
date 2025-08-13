import Foundation
import Combine

// MARK: - AuthenticationViewModel

class AuthenticationViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var loggedInUser: User? = nil
    @Published var errorMessage: String?

    func login() {
        if let user = DatabaseManager.shared.validateUser(username: username, password: password) {
            loggedInUser = user
            errorMessage = nil
        } else {
            errorMessage = "Invalid credentials"
        }
    }

    func logout() {
        loggedInUser = nil
        username = ""
        password = ""
    }
}

// MARK: - UserViewModel

class UserViewModel: ObservableObject {
    @Published var users: [User] = []

    func loadUsers() {
        users = DatabaseManager.shared.getAllUsers()
    }

    func addUser(_ user: User) {
        DatabaseManager.shared.createUser(user)
        loadUsers()
    }

    func updateUser(_ user: User) {
        DatabaseManager.shared.updateUser(user)
        loadUsers()
    }

    func deleteUser(id: Int64) {
        DatabaseManager.shared.deleteUser(by: id)
        loadUsers()
    }
}

// MARK: - ProductViewModel

class ProductViewModel: ObservableObject {
    @Published var products: [Product] = []

    func loadProducts() {
        products = DatabaseManager.shared.getAllProducts()
    }

    func addProduct(_ product: Product) {
        DatabaseManager.shared.createProduct(product)
        loadProducts()
    }

    func updateProduct(_ product: Product) {
        DatabaseManager.shared.updateProduct(product)
        loadProducts()
    }

    func deleteProduct(id: Int64) {
        DatabaseManager.shared.deleteProduct(by: id)
        loadProducts()
    }
}

// MARK: - ReferenceDataViewModel (for Roles, Sectors, Distributors)

class ReferenceDataViewModel: ObservableObject {
    @Published var roles: [String] = []
    @Published var sectors: [String] = []
    @Published var distributors: [String] = []

    func loadAll() {
        roles = DatabaseManager.shared.getAllRoles()
        sectors = DatabaseManager.shared.getAllSectors()
        distributors = DatabaseManager.shared.getAllDistributors()
    }

    func addRole(name: String) {
        DatabaseManager.shared.addRole(name)
        roles = DatabaseManager.shared.getAllRoles()
    }

    func addSector(name: String) {
        DatabaseManager.shared.addSector(name)
        sectors = DatabaseManager.shared.getAllSectors()
    }

    func addDistributor(name: String) {
        DatabaseManager.shared.addDistributor(name)
        distributors = DatabaseManager.shared.getAllDistributors()
    }
}

