//
//  Models.swift
//  Estimate App
//

import Foundation
import SwiftData

enum EstimateStatus: String, Codable {
    case draft = "Draft"
    case sent = "Sent"
}

@Model
final class LineItem: Identifiable {
    var id: UUID
    var name: String
    var quantity: Double
    var pricePerUnit: Double
    var sortOrder: Int

    var total: Double {
        quantity * pricePerUnit
    }

    var estimate: Estimate?

    init(id: UUID = UUID(), name: String = "", quantity: Double = 1, pricePerUnit: Double = 0, sortOrder: Int = 0) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.pricePerUnit = pricePerUnit
        self.sortOrder = sortOrder
    }
}

@Model
final class Estimate: Identifiable {
    var id: UUID
    var customerName: String
    var phoneNumber: String
    var jobDescription: String
    var date: Date
    var subtotal: Double
    var tax: Double
    var total: Double
    var taxEnabled: Bool
    var statusRaw: String
    var createdAt: Date

    var status: EstimateStatus {
        get { EstimateStatus(rawValue: statusRaw) ?? .draft }
        set { statusRaw = newValue.rawValue }
    }

    @Relationship(deleteRule: .cascade, inverse: \LineItem.estimate)
    var lineItems: [LineItem] = []

    init(
        id: UUID = UUID(),
        customerName: String = "",
        phoneNumber: String = "",
        jobDescription: String = "",
        date: Date = Date(),
        subtotal: Double = 0,
        tax: Double = 0,
        total: Double = 0,
        taxEnabled: Bool = false,
        status: EstimateStatus = .draft,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.customerName = customerName
        self.phoneNumber = phoneNumber
        self.jobDescription = jobDescription
        self.date = date
        self.subtotal = subtotal
        self.tax = tax
        self.total = total
        self.taxEnabled = taxEnabled
        self.statusRaw = status.rawValue
        self.createdAt = createdAt
    }

    func recalculateTotals(taxRate: Double) {
        subtotal = lineItems.reduce(0) { $0 + $1.total }
        if taxEnabled {
            tax = subtotal * (taxRate / 100)
        } else {
            tax = 0
        }
        total = subtotal + tax
    }
}

@Model
final class CompanySettings {
    var id: UUID
    var companyName: String
    var phoneNumber: String
    var defaultTaxRate: Double
    var logoData: Data?

    init(
        id: UUID = UUID(),
        companyName: String = "",
        phoneNumber: String = "",
        defaultTaxRate: Double = 8.0,
        logoData: Data? = nil
    ) {
        self.id = id
        self.companyName = companyName
        self.phoneNumber = phoneNumber
        self.defaultTaxRate = defaultTaxRate
        self.logoData = logoData
    }
}
