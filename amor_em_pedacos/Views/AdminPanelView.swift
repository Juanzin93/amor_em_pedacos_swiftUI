import SwiftUI

struct AdminPanelView: View {
    enum PanelSection {
        case users, products
    }

    @State private var selectedSection: PanelSection = .users

    // User Management State
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var username = ""
    @State private var password = ""
    @State private var selectedRole = "Admin"
    @State private var selectedSector = "Management"
    @State private var salary = ""
    @State private var userList: [User] = []
    @State private var selectedUser: User?
    @State private var userSearch = ""

    // Product Management State
    @State private var name = ""
    @State private var amount = ""
    @State private var selectedDistributor = "Restaurant Depot"
    @State private var selectedProductSector = "Kitchen"
    @State private var price = ""
    @State private var productList: [Product] = []
    @State private var selectedProduct: Product?
    @State private var productSearch = ""
    @State var selectedProductSectors: [String] = []
    
    @State private var showingAddRoleSheet = false


    let roles = DatabaseManager.shared.getAllRoles()
    let sectors = DatabaseManager.shared.getAllSectors()
    let distributors = DatabaseManager.shared.getAllDistributors()

    var body: some View {
        NavigationView {
            List {
                Button("Manage Users") { selectedSection = .users }
                Button("Manage Products") { selectedSection = .products }
            }
            .frame(minWidth: 150)
            .listStyle(SidebarListStyle())

            switch selectedSection {
            case .users:
                ManageUsersView(
                    firstName: $firstName,
                    lastName: $lastName,
                    username: $username,
                    password: $password,
                    selectedRole: $selectedRole,
                    selectedSector: $selectedSector,
                    salary: $salary,
                    userList: $userList,
                    selectedUser: $selectedUser,
                    userSearch: $userSearch,
                    roles: roles,
                    sectors: sectors,
                    addUser: addUser,
                    editUser: editUser,
                    removeUser: removeUser,
                    loadUser: loadUser
                )

            case .products:
                ManageProductsView(
                    name: $name,
                    amount: $amount,
                    selectedDistributor: $selectedDistributor,
                    selectedProductSector: $selectedProductSector,
                    price: $price,
                    productList: $productList,
                    selectedProduct: $selectedProduct,
                    productSearch: $productSearch,
                    selectedProductSectors: $selectedProductSectors,
                    addProduct: addProduct,
                    editProduct: editProduct,
                    removeProduct: removeProduct,
                    loadProduct: loadProduct
                )
            }
        }
        .frame(minWidth: 900, minHeight: 600)
        .onAppear {
            userList = DatabaseManager.shared.fetchUsers()
            productList = DatabaseManager.shared.fetchProducts()
        }
    }

    // MARK: - User CRUD Actions
    func addUser() {
        guard let salaryDouble = Double(salary) else { return }
        let newUser = User(id: Int64(), firstName: firstName, lastName: lastName, username: username, password: password, role: selectedRole, sector: selectedSector, salary: salaryDouble)
        DatabaseManager.shared.createUser(newUser)
        userList = DatabaseManager.shared.fetchUsers()
        clearUserFields()
    }

    func editUser() {
        guard var selectedUser = selectedUser,
              let salaryDouble = Double(salary) else { return }

        selectedUser.firstName = firstName
        selectedUser.lastName = lastName
        selectedUser.username = username
        selectedUser.password = password
        selectedUser.role = selectedRole
        selectedUser.sector = selectedSector
        selectedUser.salary = salaryDouble

        DatabaseManager.shared.updateUser(selectedUser)
        userList = DatabaseManager.shared.fetchUsers()
    }

    func removeUser() {
        guard let selectedUser = selectedUser else { return }
        DatabaseManager.shared.deleteUser(by: selectedUser.id)
        userList = DatabaseManager.shared.fetchUsers()
        clearUserFields()
    }

    func loadUser(_ user: User?) {
        guard let user = user else { return clearUserFields() }
        firstName = user.firstName
        lastName = user.lastName
        username = user.username
        password = user.password
        selectedRole = user.role
        selectedSector = user.sector
        salary = String(user.salary)
        selectedUser = user
    }

    func clearUserFields() {
        firstName = ""
        lastName = ""
        username = ""
        password = ""
        selectedRole = roles.first ?? ""
        selectedSector = sectors.first ?? ""
        salary = ""
        selectedUser = nil
    }

    // MARK: - Product CRUD Actions
    func addProduct() {
        guard let amountInt = Int(amount), let priceDouble = Double(price) else { return }

        // Join selected sectors into a single string
        let sectorsString = selectedProductSectors.joined(separator: ", ")

        let newProduct = Product(
            id: Int64(),
            name: name,
            amount: amountInt,
            price: priceDouble,
            distributor: selectedDistributor,
            sector: sectorsString
        )

        DatabaseManager.shared.createProduct(newProduct)
        productList = DatabaseManager.shared.fetchProducts()
        clearProductFields()
    }

    func editProduct() {
        guard var product = selectedProduct,
              let amountInt = Int(amount),
              let priceDouble = Double(price) else { return }

        let sectorsString = selectedProductSectors.joined(separator: ", ")

        product.name = name
        product.amount = amountInt
        product.price = priceDouble
        product.distributor = selectedDistributor
        product.sector = sectorsString

        DatabaseManager.shared.updateProduct(product)
        productList = DatabaseManager.shared.fetchProducts()
    }
    
    func removeProduct() {
        guard let selectedProduct = selectedProduct else { return }
        DatabaseManager.shared.deleteProduct(by: selectedProduct.id)
        productList = DatabaseManager.shared.fetchProducts()
        clearProductFields()
    }

    func loadProduct(_ product: Product?) {
        guard let product = product else {
            clearProductFields()
            return
        }
        
        // Clear previous fields
        clearProductFields()
        
        // Load product values
        name = product.name
        amount = String(product.amount)
        selectedDistributor = product.distributor
        
        // Split the saved comma-separated sectors into array
        selectedProductSectors = product.sector
            .split(separator: ",")                       // Split by comma
            .map { $0.trimmingCharacters(in: .whitespaces) } // Remove extra spaces
        
        // Price and selected product
        price = String(product.price)
        selectedProduct = product
    }


    func toggleSector(_ sector: String) {
        if let index = selectedProductSectors.firstIndex(of: sector) {
            selectedProductSectors.remove(at: index)
        } else {
            selectedProductSectors.append(sector)
        }
    }
    
    func clearProductFields() {
        name = ""
        amount = ""
        selectedDistributor = distributors.first ?? ""
        selectedProductSectors.removeAll()
        price = ""
        selectedProduct = nil
    }
}


struct AdminPanelView_Previews: PreviewProvider {
    static var previews: some View {
        AdminPanelView()
    }
}
