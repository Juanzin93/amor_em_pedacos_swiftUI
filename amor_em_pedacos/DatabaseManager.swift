import SQLite
import Foundation

class DatabaseManager {
    static let shared = DatabaseManager()
    private var db: Connection!

    //tables
    private let users = Table("users")
    private let products = Table("products")
    private let roles = Table("roles")
    private let sectors = Table("sectors")
    private let distributors = Table("distributors")
    private let changeLogs = Table("change_logs")
    
    //users
    private let id = Expression<Int64>("id")
    private let firstName = Expression<String>("firstName")
    private let lastName = Expression<String>("lastName")
    private let username = Expression<String>("username")
    private let password = Expression<String>("password")
    private let role = Expression<String>("role")
    private let sector = Expression<String>("sector")
    private let salary = Expression<Double>("salary")
    
    //products
    private let name = Expression<String>("name")
    private let amount = Expression<Int>("amount")
    private let distributor = Expression<String>("distributor")
    private let productSectors = Expression<String>("sectors")
    private let price = Expression<Double>("price")
    
    //logs
    private let productName = Expression<String>("product")
    private let oldAmount = Expression<Int>("oldAmount")
    private let newAmount = Expression<Int>("newAmount")
    private let timestamp = Expression<Date>("timestamp")

    private init() {
        do {
            let path = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
            db = try Connection("\(path)/app.sqlite3")
                        
            try db.run(users.create(ifNotExists: true) { t in
                t.column(id, primaryKey: true)
                t.column(firstName)
                t.column(lastName)
                t.column(username)
                t.column(password)
                t.column(role)
                t.column(sector)
                t.column(salary)
            })

            try db.run(products.create(ifNotExists: true) { t in
                t.column(id, primaryKey: true)
                t.column(name)
                t.column(amount)
                t.column(distributor)
                t.column(sector)
                t.column(price)
            })
            
            try db.run(changeLogs.create(ifNotExists: true) { t in
                    t.column(id, primaryKey: .autoincrement)
                    t.column(username)
                    t.column(productName)
                    t.column(oldAmount)
                    t.column(newAmount)
                    t.column(timestamp, defaultValue: Date())
            })
            
            try db.run(roles.create(ifNotExists: true) { t in
                t.column(id, primaryKey: true)
                t.column(name, unique: true)
            })
            
            try db.run(sectors.create(ifNotExists: true) { t in
                t.column(id, primaryKey: true)
                t.column(name, unique: true)
            })

            try db.run(distributors.create(ifNotExists: true) { t in
                t.column(id, primaryKey: true)
                t.column(name, unique: true)
            })
            
            insertDefaultAdminUserIfNeeded()

        } catch {
            print("Database init failed: \(error)")
        }
    }
    
    private func insertDefaultAdminUserIfNeeded() {
        guard let db = db else { return }

        let usersTable = Table("users")
        let count = try? db.scalar(usersTable.count)
        
        if count == 0 {
            let firstName = Expression<String>("firstName")
            let lastName = Expression<String>("lastName")
            let username = Expression<String>("username")
            let password = Expression<String>("password")
            let role = Expression<String>("role")
            let sector = Expression<String>("sector")
            let salary = Expression<String>("salary")

            let insert = usersTable.insert(
                firstName <- "Admin",
                lastName <- "User",
                username <- "admin",
                password <- "admin123", // you may want to hash this
                role <- "Admin",
                sector <- "Management",
                salary <- "0"
            )

            do {
                try db.run(insert)
                print("Default admin user inserted.")
            } catch {
                print("Failed to insert default admin user: \(error)")
            }
        }
    }


    // MARK: - User Methods

    func fetchUsers() -> [User] {
        do {
            return try db.prepare(users).map {
                User(
                    id: $0[id],
                    firstName: $0[firstName],
                    lastName: $0[lastName],
                    username: $0[username],
                    password: $0[password],
                    role: $0[role],
                    sector: $0[sector],
                    salary: $0[salary]
                )
            }
        } catch {
            print("Fetch users failed: \(error)")
            return []
        }
    }

    func createUser(_ user: User) {
        do {
            try db.run(users.insert(
                firstName <- user.firstName,
                lastName <- user.lastName,
                username <- user.username,
                password <- user.password,
                role <- user.role,
                sector <- user.sector,
                salary <- user.salary
            ))
        } catch {
            print("Create user failed: \(error)")
        }
    }

    func updateUser(_ user: User) {
        let userRow = users.filter(id == user.id)
        do {
            try db.run(userRow.update(
                firstName <- user.firstName,
                lastName <- user.lastName,
                username <- user.username,
                password <- user.password,
                role <- user.role,
                sector <- user.sector,
                salary <- user.salary
            ))
        } catch {
            print("Update user failed: \(error)")
        }
    }

    func deleteUser(by id: Int64) {
        let userTable = Table("users")
        let userId = Expression<Int64>("id")

        do {
            let user = userTable.filter(userId == id)
            try db.run(user.delete())
        } catch {
            print("Failed to delete user: \(error)")
        }
    }

    // MARK: - Product Methods

    func fetchProducts() -> [Product] {
        do {
            return try db.prepare(products).map {
                Product(
                    id: $0[id],
                    name: $0[name],
                    amount: $0[amount],
                    price: $0[price],
                    distributor: $0[distributor],
                    sector: $0[sector]
                )
            }
        } catch {
            print("Fetch products failed: \(error)")
            return []
        }
    }

    func createProduct(_ product: Product) {
        do {
            try db.run(products.insert(
                name <- product.name,
                amount <- product.amount,
                distributor <- product.distributor,
                productSectors <- product.sector,
                price <- product.price
            ))
        } catch {
            print("Create product failed: \(error)")
        }
    }

    func updateProduct(_ product: Product) {
        let productRow = products.filter(id == product.id)
        do {
            try db.run(productRow.update(
                name <- product.name,
                amount <- product.amount,
                distributor <- product.distributor,
                sector <- product.sector,
                price <- product.price
            ))
        } catch {
            print("Update product failed: \(error)")
        }
    }
    
    func updateProductAmount(_ product: Product) {
        let productRow = products.filter(id == product.id)
        do {
            try db.run(productRow.update(
                amount <- product.amount
            ))
        } catch {
            print("Update product failed: \(error)")
        }
    }

    func deleteProduct(by id: Int64) {
        let productTable = Table("products")
        let productId = Expression<Int64>("id")

        do {
            let product = productTable.filter(productId == id)
            try db.run(product.delete())
        } catch {
            print("Delete failed: \(error)")
        }
    }
    
    func validateUser(username: String, password: String) -> User? {
        let usersTable = Table("users")
        let usernameColumn = Expression<String>("username")
        let passwordColumn = Expression<String>("password")

        do {
            if let row = try db.pluck(usersTable.filter(usernameColumn == username && passwordColumn == password)) {
                let id = row[Expression<Int64>("id")]
                let firstName = row[Expression<String>("firstName")]
                let lastName = row[Expression<String>("lastName")]
                let role = row[Expression<String>("role")]
                let sector = row[Expression<String>("sector")]
                let salary = row[Expression<Double>("salary")]

                return User(
                    id: id,
                    firstName: firstName,
                    lastName: lastName,
                    username: username,
                    password: password,
                    role: role,
                    sector: sector,
                    salary: salary
                )
            }
        } catch {
            print("Login error: \(error)")
        }

        return nil
    }

    func getAllUsers() -> [User] {
        var users: [User] = []
        let usersTable = Table("users")

        do {
            for row in try db.prepare(usersTable) {
                let user = User(
                    id: row[Expression<Int64>("id")],
                    firstName: row[Expression<String>("firstName")],
                    lastName: row[Expression<String>("lastName")],
                    username: row[Expression<String>("username")],
                    password: row[Expression<String>("password")],
                    role: row[Expression<String>("role")],
                    sector: row[Expression<String>("sector")],
                    salary: row[Expression<Double>("salary")]
                )
                users.append(user)
            }
        } catch {
            print("Error fetching users: \(error)")
        }
        return users
    }

    func getAllProducts() -> [Product] {
        var products: [Product] = []
        let productsTable = Table("products")

        do {
            for row in try db.prepare(productsTable) {
                let product = Product(
                    id: row[Expression<Int64>("id")],
                    name: row[Expression<String>("name")],
                    amount: row[Expression<Int>("amount")],
                    price: row[Expression<Double>("price")],
                    distributor: row[Expression<String>("distributor")],
                    sector: row[Expression<String>("sector")]
                )
                products.append(product)
            }
        } catch {
            print("Error fetching products: \(error)")
        }
        return products
    }

    func getAllRoles() -> [String] {
        var roles: [String] = []
        let table = Table("roles")
        let roleCol = Expression<String>("name")

        do {
            for row in try db.prepare(table) {
                roles.append(row[roleCol])
            }
        } catch {
            print("Error fetching roles: \(error)")
        }
        return roles
    }

    func getAllSectors() -> [String] {
        var sectors: [String] = []
        let table = Table("sectors")
        let sectorCol = Expression<String>("name")

        do {
            for row in try db.prepare(table) {
                sectors.append(row[sectorCol])
            }
        } catch {
            print("Error fetching sectors: \(error)")
        }
        return sectors
    }

    func getAllDistributors() -> [String] {
        var distributors: [String] = []
        let table = Table("distributors")
        let distCol = Expression<String>("name")

        do {
            for row in try db.prepare(table) {
                distributors.append(row[distCol])
            }
        } catch {
            print("Error fetching distributors: \(error)")
        }
        return distributors
    }

    func addRole(_ role: String) {
        let table = Table("roles")
        let nameCol = Expression<String>("name")
        let insert = table.insert(nameCol <- role)

        do {
            try db.run(insert)
        } catch {
            print("Failed to insert role: \(error)")
        }
    }

    func addSector(_ sector: String) {
        let table = Table("sectors")
        let nameCol = Expression<String>("name")
        let insert = table.insert(nameCol <- sector)

        do {
            try db.run(insert)
        } catch {
            print("Failed to insert sector: \(error)")
        }
    }

    func addDistributor(_ distributor: String) {
        let table = Table("distributors")
        let nameCol = Expression<String>("name")
        let insert = table.insert(nameCol <- distributor)

        do {
            try db.run(insert)
        } catch {
            print("Failed to insert distributor: \(error)")
        }
    }
    
    //MARK: - LOG METHODS

    func insertChangeLog(user: User, product: Product, oldValue: Int, newValue: Int) {
        do {
            let insert = changeLogs.insert(
                username <- "\(user.firstName) \(user.lastName)",
                productName <- product.name,
                oldAmount <- oldValue,
                newAmount <- newValue,
                timestamp <- Date()
            )
            
            try db.run(insert)
            print("Logged change: \(user.firstName) \(user.lastName) changed \(product.name) from \(oldAmount) to \(newAmount)")
            
        } catch {
            print("Failed to log change: \(error)")
        }
    }

    func fetchChangeLogs() -> [ChangeLog] {
        do {
            return try db.prepare(changeLogs.order(timestamp.desc)).map {
                ChangeLog(
                    id: $0[id],
                    user: $0[username],
                    product: $0[productName],
                    oldAmount: $0[oldAmount],
                    newAmount: $0[newAmount],
                    timestamp: $0[timestamp]
                )
            }
        } catch {
            print("Fetch change logs failed: \(error)")
            return []
        }
    }
    
}

    
