import SwiftUI

struct ManageProductsView: View {
    @Binding var name: String
    @Binding var amount: String
    @Binding var selectedDistributor: String
    @Binding var selectedProductSector: String
    @Binding var price: String
    @Binding var productList: [Product]
    @Binding var selectedProduct: Product?
    @Binding var productSearch: String
    @State private var selectedProductSectors: [String] = []
    
    @State private var distributors: [String] = {
        var dbDistributors = DatabaseManager.shared.getAllDistributors() // Returns [String]
        dbDistributors.append("Add New Distributor")
        return dbDistributors
    }()
    @State private var showingAddDistributorSheet = false
    @State private var sectors: [String] = {
        var dbSectors = DatabaseManager.shared.getAllSectors() // Returns [String]
        dbSectors.append("Add New Sector")
        return dbSectors
    }()
    @State private var showingAddSectorSheet = false


    let addProduct: () -> Void
    let editProduct: () -> Void
    let removeProduct: () -> Void
    let loadProduct: (Product?) -> Void

    var filteredProducts: [Product] {
        if productSearch.isEmpty { return productList }
        return productList.filter { $0.name.localizedCaseInsensitiveContains(productSearch) }
    }
    
    func toggleSector(_ sector: String) {
        if let index = selectedProductSectors.firstIndex(of: sector) {
            selectedProductSectors.remove(at: index)
        } else {
            selectedProductSectors.append(sector)
        }
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Manage Products")
                .font(.title)
                .padding()

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Group {
                        TextField("Product", text: $name)
                        TextField("Amount", text: $amount)
                        Picker("Distributor", selection: $selectedDistributor) {
                            ForEach(distributors, id: \.self) { Text($0) }
                        }
                        .onChange(of: selectedDistributor) { newValue in
                            if newValue == "Add New Distributor" {
                                showingAddDistributorSheet = true
                                selectedDistributor = "" // Reset so the user can select something else later
                            }
                        }
                        // Multi-select sector picker
                               VStack(alignment: .leading) {
                                   Text("Sectors")
                                       .font(.headline)
                                   
                                   // List of checkboxes
                                   ForEach(sectors, id: \.self) { sector in
                                       HStack {
                                           Button(action: {
                                               toggleSector(sector)
                                           }) {
                                               HStack {
                                                   Image(systemName: selectedProductSectors.contains(sector) ? "checkmark.square" : "square")
                                                   Text(sector)
                                               }
                                           }
                                           .buttonStyle(PlainButtonStyle())
                                       }
                                   }
                                   
                                   // Add "Add New Sector" button
                                   Button("Add New Sector") {
                                       showingAddSectorSheet = true
                                   }
                                   .padding(.top, 4)
                               }
                               .padding()
                               .sheet(isPresented: $showingAddSectorSheet) {
                                   AddSectorSheetView { newSector in
                                       DatabaseManager.shared.addSector(newSector)
                                       sectors = DatabaseManager.shared.getAllSectors()
                                       selectedProductSectors.append(newSector)
                                   }
                               }
                        TextField("Price", text: $price)
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                    HStack {
                        Button("Add", action: addProduct)
                        Button("Edit", action: editProduct).disabled(selectedProduct == nil)
                        Button("Remove", action: removeProduct).disabled(selectedProduct == nil)
                    }
                }
                .frame(maxWidth: 300)
                .padding()
                .sheet(isPresented: $showingAddDistributorSheet) {
                    AddDistributorSheetView { newDistributor in
                        DatabaseManager.shared.addDistributor(newDistributor)
                        distributors = DatabaseManager.shared.getAllDistributors() + ["Add New Distributor"]
                        selectedDistributor = newDistributor
                    }
                }
                .sheet(isPresented: $showingAddSectorSheet) {
                    AddSectorSheetView { newSector in
                        DatabaseManager.shared.addSector(newSector)
                        sectors = DatabaseManager.shared.getAllSectors() + ["Add New Sector"]
                        selectedProductSector = newSector
                    }
                }

                VStack {
                    TextField("Search Product", text: $productSearch)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    List(selection: $selectedProduct) {
                        ForEach(filteredProducts, id: \.id) { product in
                            Text(product.name)
                                .tag(product)
                        }
                    }
                    .onChange(of: selectedProduct) { newSelection in
                        if let product = newSelection {
                            loadProduct(product)
                        }
                    }

                }
                .padding()
            }
        }
    }
}
