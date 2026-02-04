//
//  PreviewView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

struct PreviewView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var estimate: Estimate
    @Query private var companySettings: [CompanySettings]
    var onEditItems: () -> Void
    var onSend: () -> Void

    private var taxRate: Double {
        companySettings.first?.defaultTaxRate ?? 8.0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Preview Estimate")
                .font(AppStyles.titleFont)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 8)

            VStack(alignment: .leading, spacing: 16) {
                Text("Subtotal: \(formatCurrency(estimate.subtotal))")
                    .font(AppStyles.bodyFont)

                HStack {
                    Toggle("Add tax (\(Int(taxRate))%)", isOn: $estimate.taxEnabled)
                        .font(AppStyles.bodyFont)
                        .onChange(of: estimate.taxEnabled) { _, _ in
                            estimate.recalculateTotals(taxRate: taxRate)
                        }
                }

                if estimate.taxEnabled {
                    Text("Tax: \(formatCurrency(estimate.tax))")
                        .font(AppStyles.bodyFont)
                        .foregroundColor(.secondary)
                }

                Divider()

                Text("Total: \(formatCurrency(estimate.total))")
                    .font(AppStyles.largeFont)
                    .frame(maxWidth: .infinity)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(8)

            Spacer()

            VStack(spacing: 12) {
                Button("Edit Items") {
                    onEditItems()
                }
                .primaryButton()

                Button("Send to Customer") {
                    onSend()
                }
                .primaryButton()
            }
            .padding(20)
        }
        .padding(24)
        .background(Color.white)
        .onAppear {
            estimate.recalculateTotals(taxRate: taxRate)
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}
