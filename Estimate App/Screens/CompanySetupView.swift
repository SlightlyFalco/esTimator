//
//  CompanySetupView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

struct CompanySetupView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var settings: CompanySettings
    var onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Company Setup")
                .font(AppStyles.titleFont)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 8)

            Text("Enter your company details. You can change these later.")
                .font(AppStyles.bodyFont)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Company name")
                    .font(AppStyles.labelFont)
                TextField("Your company name", text: $settings.companyName)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Phone number")
                    .font(AppStyles.labelFont)
                TextField("Your phone number", text: $settings.phoneNumber)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
                    .keyboardType(.phonePad)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Default tax rate (%)")
                    .font(AppStyles.labelFont)
                TextField("8", text: Binding(
                    get: { settings.defaultTaxRate == 0 ? "" : String(format: "%.1f", settings.defaultTaxRate) },
                    set: { settings.defaultTaxRate = Double($0) ?? 8.0 }
                ))
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
                    .keyboardType(.decimalPad)
            }

            Spacer()

            Button("Done") {
                onDone()
            }
            .primaryButton()
        }
        .padding(24)
        .background(Color.white)
    }
}
