//
//  HomeView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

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
