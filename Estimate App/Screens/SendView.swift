//
//  SendView.swift
//  Estimate App
//

import SwiftUI
import SwiftData
import MessageUI
import UIKit

struct SendView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var estimate: Estimate
    @Query private var companySettings: [CompanySettings]
    var onDone: () -> Void

    @State private var showMailComposer = false
    @State private var showMessageComposer = false
    @State private var showPrintSheet = false
    @State private var showMailError = false
    @State private var showMessageError = false

    private var company: CompanySettings? {
        companySettings.first
    }

    private var messageBody: String {
        var text = "Hi \(estimate.customerName),\n\n"
        text += "Here is your estimate for \(estimate.jobDescription).\n\n"
        text += "Total: \(formatCurrency(estimate.total))\n\n"
        if let c = company, !c.companyName.isEmpty {
            text += "\(c.companyName)"
            if !c.phoneNumber.isEmpty {
                text += "\n\(c.phoneNumber)"
            }
        }
        return text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Send to Customer")
                .font(AppStyles.titleFont)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 8)

            Text("Choose how to send this estimate:")
                .font(AppStyles.bodyFont)
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                Button("Send via Text Message") {
                    if MFMessageComposeViewController.canSendText() {
                        showMessageComposer = true
                    } else {
                        showMessageError = true
                    }
                }
                .primaryButton()

                Button("Send via Email") {
                    if MFMailComposeViewController.canSendMail() {
                        showMailComposer = true
                    } else {
                        showMailError = true
                    }
                }
                .primaryButton()

                Button("Print") {
                    showPrintSheet = true
                }
                .primaryButton()
            }

            Spacer()

            Button("Done") {
                estimate.status = .sent
                onDone()
            }
            .primaryButton()
            .padding(20)
        }
        .padding(24)
        .background(Color.white)
        .sheet(isPresented: $showMailComposer) {
            MailComposeView(
                recipients: [],
                subject: "Estimate: \(estimate.jobDescription)",
                body: messageBody,
                pdfData: PDFGenerator.generatePDF(estimate: estimate, companySettings: company),
                onComplete: {
                    estimate.status = .sent
                    showMailComposer = false
                    onDone()
                },
                onCancel: {
                    showMailComposer = false
                }
            )
        }
        .sheet(isPresented: $showMessageComposer) {
            MessageComposeView(
                recipients: [estimate.phoneNumber],
                body: messageBody,
                onComplete: {
                    estimate.status = .sent
                    showMessageComposer = false
                    onDone()
                },
                onCancel: {
                    showMessageComposer = false
                }
            )
        }
        .sheet(isPresented: $showPrintSheet) {
            PrintPreviewView(estimate: estimate, companySettings: company) {
                estimate.status = .sent
                showPrintSheet = false
                onDone()
            }
        }
        .alert("Cannot Send", isPresented: $showMailError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This device cannot send email. Add an email account in Settings.")
        }
        .alert("Cannot Send", isPresented: $showMessageError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This device cannot send text messages.")
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}

struct MailComposeView: UIViewControllerRepresentable {
    let recipients: [String]
    let subject: String
    let body: String
    let pdfData: Data?
    let onComplete: () -> Void
    let onCancel: () -> Void

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients(recipients)
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        if let data = pdfData {
            vc.addAttachmentData(data, mimeType: "application/pdf", fileName: "Estimate.pdf")
        }
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onComplete: onComplete, onCancel: onCancel)
    }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let onComplete: () -> Void
        let onCancel: () -> Void

        init(onComplete: @escaping () -> Void, onCancel: @escaping () -> Void) {
            self.onComplete = onComplete
            self.onCancel = onCancel
        }

        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            controller.dismiss(animated: true)
            if result == .sent {
                onComplete()
            } else {
                onCancel()
            }
        }
    }
}

struct MessageComposeView: UIViewControllerRepresentable {
    let recipients: [String]
    let body: String
    let onComplete: () -> Void
    let onCancel: () -> Void

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        vc.messageComposeDelegate = context.coordinator
        vc.recipients = recipients
        vc.body = body
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onComplete: onComplete, onCancel: onCancel)
    }

    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let onComplete: () -> Void
        let onCancel: () -> Void

        init(onComplete: @escaping () -> Void, onCancel: @escaping () -> Void) {
            self.onComplete = onComplete
            self.onCancel = onCancel
        }

        func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
            controller.dismiss(animated: true)
            if result == .sent {
                onComplete()
            } else {
                onCancel()
            }
        }
    }
}

struct PrintPreviewView: View {
    let estimate: Estimate
    let companySettings: CompanySettings?
    var onDone: () -> Void

    private var pdfData: Data? {
        PDFGenerator.generatePDF(estimate: estimate, companySettings: companySettings)
    }

    var body: some View {
        NavigationStack {
            if let data = pdfData {
                PDFKitView(data: data)
                .navigationTitle("Print Estimate")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            onDone()
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Print") {
                            if let data = pdfData {
                                printPDF(data)
                            }
                            onDone()
                        }
                    }
                }
            } else {
                Text("Unable to generate PDF")
                    .font(AppStyles.bodyFont)
            }
        }
    }

    private func printPDF(_ data: Data) {
        guard let pdfDocument = PDFDocument(data: data) else { return }
        let printInfo = UIPrintInfo.printInfo()
        printInfo.outputType = .general
        printInfo.jobName = "Estimate"

        let printController = UIPrintInteractionController.shared
        printController.printInfo = printInfo
        printController.printingItem = data
        printController.present(animated: true)
    }
}

struct PDFKitView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        if let document = PDFDocument(data: data) {
            pdfView.document = document
        }
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {}
}
