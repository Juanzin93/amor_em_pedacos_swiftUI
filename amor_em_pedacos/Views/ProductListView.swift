import SwiftUI

struct ProductListView: View {
    @State private var searchText: String = ""
    @State private var selectedFilter: String = "Product"
    @State private var products: [Product] = []
    
    @State private var sortField: String = "Product"
    @State private var sortAscending: Bool = true

    let filters = ["Product", "Amount", "Price", "Distributor", "Sector"]

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                TextField("Search Product", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 200)

                Picker("Search by", selection: $selectedFilter) {
                    ForEach(filters, id: \.self) { Text($0) }
                }
                .pickerStyle(MenuPickerStyle())
            }
            .padding()

            List {
                HStack {
                    sortableHeader("Product")
                    sortableHeader("Amount")
                    sortableHeader("Price")
                    sortableHeader("Distributor")
                    sortableHeader("Sector")
                }
                .font(.headline)

                ForEach(sortedFilteredProducts) { product in
                    HStack {
                        Text(product.name).frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(product.amount)").frame(maxWidth: .infinity, alignment: .leading)
                        Text(String(format: "%.2f", product.price)).frame(maxWidth: .infinity, alignment: .leading)
                        Text(product.distributor).frame(maxWidth: .infinity, alignment: .leading)
                        Text(product.sector).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .navigationTitle("Product List")
        .onAppear {
            loadProductsFromDatabase()
        }
    }

    private func loadProductsFromDatabase() {
        products = DatabaseManager.shared.fetchProducts()
    }

    var sortedFilteredProducts: [Product] {
        let filtered = filteredProducts
        return filtered.sorted {
            let lhs: String
            let rhs: String
            switch sortField {
            case "Product":
                lhs = $0.name
                rhs = $1.name
            case "Amount":
                lhs = "\($0.amount)"
                rhs = "\($1.amount)"
            case "Price":
                lhs = String(format: "%.2f", $0.price)
                rhs = String(format: "%.2f", $1.price)
            case "Distributor":
                lhs = $0.distributor
                rhs = $1.distributor
            case "Sector":
                lhs = $0.sector
                rhs = $1.sector
            default:
                lhs = ""
                rhs = ""
            }
            return sortAscending ? lhs < rhs : lhs > rhs
        }
    }

    var filteredProducts: [Product] {
        if searchText.isEmpty { return products }
        return products.filter { product in
            switch selectedFilter {
            case "Product":
                return product.name.localizedCaseInsensitiveContains(searchText)
            case "Distributor":
                return product.distributor.localizedCaseInsensitiveContains(searchText)
            case "Sector":
                return product.sector.localizedCaseInsensitiveContains(searchText)
            case "Amount":
                return "\(product.amount)".contains(searchText)
            case "Price":
                return String(format: "%.2f", product.price).contains(searchText)
            default:
                return false
            }
        }
    }

    @ViewBuilder
    private func sortableHeader(_ title: String) -> some View {
        Button(action: {
            if sortField == title {
                sortAscending.toggle()
            } else {
                sortField = title
                sortAscending = true
            }
        }) {
            HStack {
                Text(title)
                if sortField == title {
                    Image(systemName: sortAscending ? "arrow.up" : "arrow.down")
                        .font(.caption)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(BorderlessButtonStyle())
    }
}
