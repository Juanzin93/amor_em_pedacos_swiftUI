import SwiftUI
import AppKit
import UniformTypeIdentifiers
import PDFKit

struct ProductListView: View {
    
    @Binding var isDarkMode: Bool
    @State private var searchText: String = ""
    @State private var selectedFilter: String = "Product"
    @State private var products: [Product] = []
    
    // ↙️ Track only the highlighted row’s ID
    @State private var highlightedProductId: Product.ID? = nil
    // ↙️ Track the product to edit (for sheet)
    @State private var editingProduct: Product? = nil

    @State private var sortField: String = "Product"
    @State private var sortAscending: Bool = true
    
    @State private var showResetConfirmation = false
    
    let user: User
    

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

                if user.role == "Admin" {
                    Button("Export to PDF") {
                        exportProductsAsPDF()
                    }
                    .font(.headline)
                    .padding(6)
                    .frame(maxWidth: 60)
                    .background(Color.pink)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    .alert(isPresented: $showResetConfirmation) {
                        Alert(
                            title: Text("Reset Products?"),
                            message: Text("Do you want to reset all product amounts to 0 after printing?"),
                            primaryButton: .destructive(Text("Reset")) {
                                resetProducts()
                            },
                            secondaryButton: .cancel()
                        )
                    }
                }
            }
            .padding()

            List {
                // Header
                HStack {
                    sortableHeader("Product")
                    sortableHeader("Amount")
                    sortableHeader("Price")
                    sortableHeader("Distributor")
                    sortableHeader("Sector")
                }
                .font(.headline)

                // Rows
                ForEach(sortedFilteredProducts) { product in
                    HStack {
                        Text(product.name)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(product.amount)")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(String(format: "%.2f", product.price))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(product.distributor)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(product.sector)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .contentShape(Rectangle())   // make entire row tappable
                    .background(
                        product.id == highlightedProductId
                        ? Color.blue.opacity(0.2)
                        : Color.clear
                    )
                    // 1) Double-tap has priority, opens the sheet:
                   .highPriorityGesture(
                       TapGesture(count: 2)
                           .onEnded {
                               editingProduct = product
                               highlightedProductId = product.id
                           }
                   )
                   // 2) Single-tap still works for highlight:
                   .onTapGesture {
                       highlightedProductId = product.id
                   }
                }
            }
        }
        .navigationTitle("Product List")
        .onAppear { loadProductsFromDatabase() }
        // Sheet bound to editingProduct
        .sheet(item: $editingProduct) { product in
            EditAmountView(
                product: product,
                amount: product.amount,
                isDarkMode: $isDarkMode,               // ↖ here
                onSave: { newAmount in
                    if let idx = products.firstIndex(where: { $0.id == product.id }) {
                        var updated = products[idx]
                        let oldAmount = updated.amount
                        updated.amount = newAmount
                        products[idx] = updated
                        DatabaseManager.shared.updateProduct(updated)
                        // log who made the change with old amount and new
                        DatabaseManager.shared.insertChangeLog(user: user, product: product, oldValue: oldAmount, newValue: newAmount)
                        print("\(user.firstName) \(user.lastName) changed \(product.name) from \(oldAmount) to \(newAmount)")
                    }
                }
            )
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


    private func exportProductsAsPDF() {
        let savePanel = NSSavePanel()
        savePanel.title = "Export Products"
        savePanel.nameFieldStringValue = "Products.pdf"
        savePanel.allowedContentTypes = [.pdf]
        
        savePanel.begin { response in
            guard response == .OK, let url = savePanel.url else { return }
            
            let pageWidth: CGFloat = 842  // Landscape A4
            let pageHeight: CGFloat = 595
            let margin: CGFloat = 20
            
            // Split products into pages
            let productsPerPage = 25
            let chunks = stride(from: 0, to: self.products.count, by: productsPerPage).map {
                Array(self.products[$0..<min($0 + productsPerPage, self.products.count)])
            }
            
            let pdfDoc = PDFDocument()
            
            for (pageIndex, chunk) in chunks.enumerated() {
                
                let tableView = VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 4) {
                        Text("Amor Em Pedaços Inventory Report")
                            .font(.title2).bold()
                        Text("Exported on \(Date(), formatter: self.dateFormatter)")
                            .font(.subheadline).foregroundColor(.black)
                        Divider().padding(.bottom, 8)
                    }
                    
                    // Table Header
                    HStack(spacing: 0) {
                        Text("Product").bold().frame(maxWidth: .infinity, alignment: .leading).padding(6).background(Color.pink).foregroundColor(.white).border(Color.black.opacity(0.3))
                        Text("Amount").bold().frame(maxWidth: .infinity, alignment: .trailing).padding(6).background(Color.pink).foregroundColor(.white).border(Color.black.opacity(0.3))
                        Text("Unit Price").bold().frame(maxWidth: .infinity, alignment: .trailing).padding(6).background(Color.pink).foregroundColor(.white).border(Color.black.opacity(0.3))
                        Text("Distributor").bold().frame(maxWidth: .infinity, alignment: .leading).padding(6).background(Color.pink).foregroundColor(.white).border(Color.black.opacity(0.3))
                        Text("Sector").bold().frame(maxWidth: .infinity, alignment: .leading).padding(6).background(Color.pink).foregroundColor(.white).border(Color.black.opacity(0.3))
                    }
                    
                    // Rows
                    ForEach(Array(chunk.enumerated()), id: \.1.id) { index, product in
                        HStack(spacing: 0) {
                            Text(product.name).frame(maxWidth: .infinity, alignment: .leading).padding(6).foregroundColor(.black)
                            Text("\(product.amount)").frame(maxWidth: .infinity, alignment: .trailing).padding(6).foregroundColor(.black)
                            Text(String(format: "$%.2f", product.price)).frame(maxWidth: .infinity, alignment: .trailing).padding(6).foregroundColor(.black)
                            Text(product.distributor).frame(maxWidth: .infinity, alignment: .leading).padding(6).foregroundColor(.black)
                            Text(product.sector).frame(maxWidth: .infinity, alignment: .leading).padding(6).foregroundColor(.black)
                        }
                        .background(index % 2 == 0 ? Color.gray.opacity(0.05) : Color.clear)
                        .border(Color.black.opacity(0.2))
                    }
                    
                    // Total row (last page only)
                    if pageIndex == chunks.count - 1 {
                        Divider().padding(.top, 4)
                        HStack(spacing: 0) {
                            Text("TOTAL").bold().frame(maxWidth: .infinity, alignment: .leading).padding(6).foregroundColor(.black)
                            Text("").frame(maxWidth: .infinity) // amount column empty
                            let totalPrice = self.products.reduce(0) { $0 + $1.price * Double($1.amount) }
                            Text(String(format: "$%.2f", totalPrice)).bold().frame(maxWidth: .infinity, alignment: .trailing).padding(6).foregroundColor(.black)
                            Text("").frame(maxWidth: .infinity)
                            Text("").frame(maxWidth: .infinity)
                        }
                        .background(Color.yellow.opacity(0.2))
                        .border(Color.black.opacity(0.3))
                    }
                    
                    Spacer()
                    
                    // Page number
                    Text("Page \(pageIndex + 1)").font(.footnote).foregroundColor(.black).padding(.top, 8)
                }
                .padding(margin)
                .frame(width: pageWidth, height: pageHeight)
                
                // Render SwiftUI view to NSImage
                let hostingView = NSHostingView(rootView: tableView)
                hostingView.frame = NSRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
                let image = NSImage(size: hostingView.frame.size)
                hostingView.cacheDisplay(in: hostingView.bounds, to: image)
                
                // Convert to PDFPage
                if let pdfPage = PDFPage(image: image) {
                    pdfDoc.insert(pdfPage, at: pdfDoc.pageCount)
                }
            }
            
            // Save PDF
            if pdfDoc.write(to: url) {
                let alert = NSAlert()
                alert.messageText = "Reset product amounts?"
                alert.informativeText = "Do you want to reset all product amounts to 0 after exporting?"
                alert.addButton(withTitle: "Yes")
                alert.addButton(withTitle: "No")
                let response = alert.runModal()
                if response == .alertFirstButtonReturn {
                    for i in self.products.indices {
                        self.products[i].amount = 0
                        DatabaseManager.shared.updateProduct(self.products[i])
                    }
                }
            } else {
                print("Failed to save PDF")
            }
        }
    }

    private var dateFormatter: DateFormatter {
        let df = DateFormatter()
        df.dateStyle = .long
        df.timeStyle = .short
        return df
    }

    private func resetProducts() {
        for index in products.indices {
            var updatedProduct = products[index]
            let oldAmount = updatedProduct.amount
            updatedProduct.amount = 0
            products[index] = updatedProduct

            DatabaseManager.shared.updateProduct(updatedProduct)

            // Log the reset
            DatabaseManager.shared.insertChangeLog(
                user: user,
                product: updatedProduct,
                oldValue: oldAmount,
                newValue: 0
            )
        }
    }
}

extension NSView {
    func cacheDisplay(in rect: NSRect, to image: NSImage) {
        let rep = bitmapImageRepForCachingDisplay(in: rect)!
        cacheDisplay(in: rect, to: rep)
        image.addRepresentation(rep)
    }
}

struct EditAmountView: View {
    let product: Product
    @State var amount: Int
    @Binding var isDarkMode: Bool
    var onSave: (Int) -> Void

    @Environment(\.presentationMode) private var presentationMode

    var body: some View {
        HStack(spacing: 60) {
                VStack{
                    Text(product.name)
                }
            
                VStack {
                    Section("Amount") {
                        Stepper("\(amount)", value: $amount, in: 0...10_000)
                    }
            }
            .navigationTitle("Edit Amount")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(amount)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .frame(minWidth: 300, minHeight: 100)
    }
}
