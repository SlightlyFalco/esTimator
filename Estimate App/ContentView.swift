//
//  ContentView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var companySettings: [CompanySettings]

    var body: some View {
        Group {
            if companySettings.isEmpty {
                CompanySetupWrapperView()
            } else {
                AppFlowView()
            }
        }
        .preferredColorScheme(.light)
        .dynamicTypeSize(.large ... .accessibility3)
    }
}

struct CompanySetupWrapperView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var companyName = ""
    @State private var phoneNumber = ""
    @State private var defaultTaxRate = "8"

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
                TextField("Your company name", text: $companyName)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Phone number")
                    .font(AppStyles.labelFont)
                TextField("Your phone number", text: $phoneNumber)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
                    .keyboardType(.phonePad)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Default tax rate (%)")
                    .font(AppStyles.labelFont)
                TextField("8", text: $defaultTaxRate)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
                    .keyboardType(.decimalPad)
            }

            Spacer()

            Button("Done") {
                let settings = CompanySettings(
                    companyName: companyName,
                    phoneNumber: phoneNumber,
                    defaultTaxRate: Double(defaultTaxRate) ?? 8.0
                )
                modelContext.insert(settings)
                try? modelContext.save()
            }
            .primaryButton()
        }
        .padding(24)
        .background(Color.white)
    }
}
