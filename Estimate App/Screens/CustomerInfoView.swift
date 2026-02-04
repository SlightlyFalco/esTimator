//
//  CustomerInfoView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

struct CustomerInfoView: View {
    @Bindable var estimate: Estimate
    var onNext: () -> Void

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Customer Information")
                .font(AppStyles.titleFont)
                .padding(.bottom, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("Customer name")
                    .font(AppStyles.labelFont)
                TextField("Name", text: $estimate.customerName)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
                    .autocapitalization(.words)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Phone number")
                    .font(AppStyles.labelFont)
                TextField("Phone", text: $estimate.phoneNumber)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
                    .keyboardType(.phonePad)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Job description")
                    .font(AppStyles.labelFont)
                TextField("What's the job?", text: $estimate.jobDescription)
                    .textFieldStyle(.roundedBorder)
                    .font(AppStyles.bodyFont)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Date")
                    .font(AppStyles.labelFont)
                Text(dateFormatter.string(from: estimate.date))
                    .font(AppStyles.bodyFont)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button("Next") {
                onNext()
            }
            .primaryButton()
        }
        .padding(24)
        .background(Color.white)
    }
}
