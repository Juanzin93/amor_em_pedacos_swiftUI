import Foundation

struct User: Identifiable, Hashable {
    var id: Int64
    var firstName: String
    var lastName: String
    var username: String
    var password: String
    var role: String
    var sector: String
    var salary: Double
}

struct Product: Identifiable, Hashable {
    let id: Int64
    var name: String
    var amount: Int
    var price: Double
    var distributor: String
    var sector: String
    var sectors: [String]
}

struct Role: Identifiable {
    let id: Int64
    var name: String
}

struct Distributor: Identifiable {
    let id: Int64
    var name: String
}

struct Sector: Identifiable {
    let id: Int64
    var name: String
}

struct ChangeLog: Identifiable {
    let id: Int64
    let user: String
    let product: String
    let oldAmount: Int
    let newAmount: Int
    let timestamp: Date
}
