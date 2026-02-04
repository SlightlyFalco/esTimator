//
//  AppFlowView.swift
//  Estimate App
//

import SwiftUI
import SwiftData

enum NewEstimateStep: Int, CaseIterable {
    case customerInfo = 0
    case lineItems = 1
    case preview = 2
    case send = 3
}

struct AppFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var companySettings: [CompanySettings]

    @State private var activeEstimate: Estimate?
    @State private var currentStep: NewEstimateStep = .customerInfo

    var body: some View {
        Group {
            if activeEstimate == nil {
                HomeContentView(
                    onNewEstimate: startNewEstimate,
                    onDuplicateEstimate: duplicateEstimate,
                    onEditEstimate: editEstimate
                )
            } else if let estimate = activeEstimate {
                NewEstimateFlowView(
                    estimate: estimate,
                    step: $currentStep,
                    onDone: {
                        activeEstimate = nil
                        currentStep = .customerInfo
                    },
                    onCancel: cancelFlow
                )
            }
        }
        .animation(nil, value: activeEstimate?.id)
    }

    private func startNewEstimate() {
        let estimate = Estimate()
        modelContext.insert(estimate)
        activeEstimate = estimate
        currentStep = .customerInfo
    }

    private func editEstimate(_ estimate: Estimate) {
        activeEstimate = estimate
        currentStep = .customerInfo
    }

    private func cancelFlow() {
        if let estimate = activeEstimate,
           estimate.lineItems.isEmpty,
           estimate.customerName.isEmpty {
            modelContext.delete(estimate)
        }
        activeEstimate = nil
        currentStep = .customerInfo
    }

    private func duplicateEstimate(_ source: Estimate) {
        let copy = Estimate(
            customerName: source.customerName,
            phoneNumber: source.phoneNumber,
            jobDescription: source.jobDescription,
            date: Date(),
            subtotal: source.subtotal,
            tax: source.tax,
            total: source.total,
            taxEnabled: source.taxEnabled,
            status: .draft
        )
        modelContext.insert(copy)
        for item in source.lineItems.sorted(by: { $0.sortOrder < $1.sortOrder }) {
            let itemCopy = LineItem(
                name: item.name,
                quantity: item.quantity,
                pricePerUnit: item.pricePerUnit,
                sortOrder: item.sortOrder
            )
            itemCopy.estimate = copy
            modelContext.insert(itemCopy)
            copy.lineItems.append(itemCopy)
        }
        activeEstimate = copy
        currentStep = .customerInfo
    }
}

struct HomeContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Estimate.createdAt, order: .reverse) private var estimates: [Estimate]
    var onNewEstimate: () -> Void
    var onDuplicateEstimate: (Estimate) -> Void
    var onEditEstimate: (Estimate) -> Void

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
                        HStack {
                            Button {
                                if estimate.status == .draft {
                                    onEditEstimate(estimate)
                                } else {
                                    onDuplicateEstimate(estimate)
                                }
                            } label: {
                                EstimateRowView(estimate: estimate)
                            }
                            .buttonStyle(.plain)
                            Button("Duplicate") {
                                onDuplicateEstimate(estimate)
                            }
                            .font(AppStyles.labelFont)
                            .foregroundColor(AppStyles.accentColor)
                            .padding(.leading, 8)
                        }
                    }
                }
                .listStyle(.plain)
            }

            Button("+ New Estimate") {
                onNewEstimate()
            }
            .primaryButton()
            .padding(20)
        }
        .background(Color.white)
    }
}

struct NewEstimateFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var estimate: Estimate
    @Binding var step: NewEstimateStep
    var onDone: () -> Void
    var onCancel: () -> Void

    @Query private var companySettings: [CompanySettings]

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case .customerInfo:
                    CustomerInfoView(estimate: estimate) {
                        step = .lineItems
                    }
                case .lineItems:
                    LineItemsView(estimate: estimate) {
                        step = .preview
                    }
                case .preview:
                    PreviewView(
                        estimate: estimate,
                        onEditItems: { step = .lineItems },
                        onSend: { step = .send }
                    )
                case .send:
                    SendView(estimate: estimate) {
                        onDone()
                    }
                }
            }
            .navigationTitle(stepTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if step != .send {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            onCancel()
                        }
                        .font(AppStyles.bodyFont)
                    }
                }
                if step == .customerInfo {
                    ToolbarItem(placement: .principal) {
                        Text("New Estimate")
                            .font(AppStyles.labelFont)
                    }
                }
            }
        }
    }

    private var stepTitle: String {
        switch step {
        case .customerInfo: return "Customer"
        case .lineItems: return "Line Items"
        case .preview: return "Preview"
        case .send: return "Send"
        }
    }
}
