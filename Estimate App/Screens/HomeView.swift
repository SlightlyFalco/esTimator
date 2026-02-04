//
//  HomeView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Estimate.createdAt, order: .reverse) private var estimates: [Estimate]

    var body: some View {
        VStack(spacing: 0) {
            Text("Estimates")
                .font(AppStyles.titleFont)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color.white)

            if estimates.isEmpty {
                Spacer()
                Text("No estimates yet")
                    .font(AppStyles.bodyFont)
                    .foregroundColor(.secondary)
                Text("Tap New Estimate to get started")
                    .font(AppStyles.labelFont)
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
                Spacer()
            } else {
                List {
                    ForEach(estimates) { estimate in
                        EstimateRowView(estimate: estimate)
                    }
                }
                .listStyle(.plain)
            }

            Button("+ New Estimate") {
                // Navigation handled by parent
            }
            .primaryButton()
            .padding(20)
        }
        .background(Color.white)
    }
}

struct EstimateRowView: View {
    let estimate: Estimate

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(estimate.customerName.isEmpty ? "No name" : estimate.customerName)
                .font(AppStyles.bodyFont)
                .foregroundColor(.primary)
            Text(formatCurrency(estimate.total))
                .font(AppStyles.labelFont)
                .foregroundColor(.secondary)
            Text(estimate.status.rawValue)
                .font(AppStyles.labelFont)
                .foregroundColor(estimate.status == .sent ? .green : .orange)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}
