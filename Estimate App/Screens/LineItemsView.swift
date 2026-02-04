//
//  LineItemsView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

struct LineItemsView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var estimate: Estimate
    @Query private var companySettings: [CompanySettings]
    var onNext: () -> Void

    @State private var showingAddItem = false
    @State private var newItemName = ""
    @State private var newItemQuantity = "1"
    @State private var newItemPrice = ""

    private var taxRate: Double {
        companySettings.first?.defaultTaxRate ?? 8.0
    }

    private var sortedItems: [LineItem] {
        estimate.lineItems.sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        VStack(spacing: 0) {
            Text("Line Items")
                .font(AppStyles.titleFont)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)

            if estimate.lineItems.isEmpty {
                Spacer()
                Text("No items yet")
                    .font(AppStyles.bodyFont)
                    .foregroundColor(.secondary)
                Text("Tap Add Item to add your first line")
                    .font(AppStyles.labelFont)
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
                Spacer()
            } else {
                List {
                    ForEach(sortedItems) { item in
                        LineItemRowView(item: item)
                    }
                }
                .listStyle(.plain)
            }

            VStack(spacing: 12) {
                Button("+ Add Item") {
                    showingAddItem = true
                }
                .primaryButton()

                Button("Next") {
                    estimate.recalculateTotals(taxRate: taxRate)
                    onNext()
                }
                .primaryButton()
            }
            .padding(20)
        }
        .background(Color.white)
        .sheet(isPresented: $showingAddItem) {
            AddItemSheet(
                name: $newItemName,
                quantity: $newItemQuantity,
                price: $newItemPrice,
                onSave: {
                    addLineItem()
                    newItemName = ""
                    newItemQuantity = "1"
                    newItemPrice = ""
                    showingAddItem = false
                },
                onCancel: {
                    newItemName = ""
                    newItemQuantity = "1"
                    newItemPrice = ""
                    showingAddItem = false
                }
            )
        }
    }

    private func addLineItem() {
        let qty = Double(newItemQuantity) ?? 1
        let price = Double(newItemPrice) ?? 0
        let item = LineItem(
            name: newItemName.isEmpty ? "Item" : newItemName,
            quantity: qty,
            pricePerUnit: price,
            sortOrder: estimate.lineItems.count
        )
        item.estimate = estimate
        modelContext.insert(item)
        estimate.lineItems.append(item)
    }
}

struct LineItemRowView: View {
    let item: LineItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.name)
                .font(AppStyles.bodyFont)
            Text("\(formatNumber(item.quantity)) × \(formatCurrency(item.pricePerUnit)) = \(formatCurrency(item.total))")
                .font(AppStyles.labelFont)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
    }

    private func formatNumber(_ n: Double) -> String {
        n == floor(n) ? String(Int(n)) : String(n)
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}

struct AddItemSheet: View {
    @Binding var name: String
    @Binding var quantity: String
    @Binding var price: String
    var onSave: () -> Void
    var onCancel: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Item name")
                        .font(AppStyles.labelFont)
                    TextField("Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                        .font(AppStyles.bodyFont)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Quantity")
                        .font(AppStyles.labelFont)
                    TextField("1", text: $quantity)
                        .textFieldStyle(.roundedBorder)
                        .font(AppStyles.bodyFont)
                        .keyboardType(.decimalPad)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Price per unit")
                        .font(AppStyles.labelFont)
                    TextField("0.00", text: $price)
                        .textFieldStyle(.roundedBorder)
                        .font(AppStyles.bodyFont)
                        .keyboardType(.decimalPad)
                }

                if let qty = Double(quantity), let p = Double(price), qty > 0 {
                    Text("Line total: \(formatCurrency(qty * p))")
                        .font(AppStyles.bodyFont)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding(24)
            .background(Color.white)
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                        .font(AppStyles.bodyFont)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave() }
                        .font(AppStyles.bodyFont)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}
