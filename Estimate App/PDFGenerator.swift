//
//  PDFGenerator.swift
//  Estimate App
//

import Foundation
import PDFKit
import UIKit


struct PDFGenerator {

    static func generatePDF(estimate: Estimate, companySettings: CompanySettings?) -> Data? {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        let maxWidth = pageWidth - margin * 2

        let pdfMetaData = [
            kCGPDFContextCreator: "Estimate App",
            kCGPDFContextAuthor: companySettings?.companyName ?? ""
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { context in
            context.beginPage()

            var y: CGFloat = margin
            let titleFont = UIFont.systemFont(ofSize: 24, weight: .bold)
            let headingFont = UIFont.systemFont(ofSize: 16, weight: .semibold)
            let bodyFont = UIFont.systemFont(ofSize: 14, weight: .regular)
            let smallFont = UIFont.systemFont(ofSize: 12, weight: .regular)

            if let company = companySettings, !company.companyName.isEmpty {
                let companyAttr: [NSAttributedString.Key: Any] = [
                    .font: titleFont,
                    .foregroundColor: UIColor.black
                ]
                (company.companyName as NSString).draw(
                    at: CGPoint(x: margin, y: y),
                    withAttributes: companyAttr
                )
                y += 30

                if !company.phoneNumber.isEmpty {
                    let phoneAttr: [NSAttributedString.Key: Any] = [
                        .font: smallFont,
                        .foregroundColor: UIColor.gray
                    ]
                    (company.phoneNumber as NSString).draw(
                        at: CGPoint(x: margin, y: y),
                        withAttributes: phoneAttr
                    )
                    y += 25
                }
            }

            y += 10

            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium

            let estimateTitle = "ESTIMATE"
            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: headingFont,
                .foregroundColor: UIColor.black
            ]
            (estimateTitle as NSString).draw(
                at: CGPoint(x: margin, y: y),
                withAttributes: titleAttr
            )
            y += 30

            let customerLabel = "Customer: \(estimate.customerName)"
            (customerLabel as NSString).draw(
                at: CGPoint(x: margin, y: y),
                withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
            )
            y += 22

            if !estimate.phoneNumber.isEmpty {
                let phoneLabel = "Phone: \(estimate.phoneNumber)"
                (phoneLabel as NSString).draw(
                    at: CGPoint(x: margin, y: y),
                    withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
                )
                y += 22
            }

            if !estimate.jobDescription.isEmpty {
                let jobLabel = "Job: \(estimate.jobDescription)"
                (jobLabel as NSString).draw(
                    at: CGPoint(x: margin, y: y),
                    withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
                )
                y += 22
            }

            let dateLabel = "Date: \(dateFormatter.string(from: estimate.date))"
            (dateLabel as NSString).draw(
                at: CGPoint(x: margin, y: y),
                withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
            )
            y += 40

            let items = estimate.lineItems.sorted { $0.sortOrder < $1.sortOrder }

            let col1Width: CGFloat = maxWidth * 0.5
            let col2Width: CGFloat = 60
            let col3Width: CGFloat = 80
            let col4Width: CGFloat = 80

            let headerAttr: [NSAttributedString.Key: Any] = [
                .font: headingFont,
                .foregroundColor: UIColor.black
            ]
            "Item".draw(at: CGPoint(x: margin, y: y), withAttributes: headerAttr)
            "Qty".draw(at: CGPoint(x: margin + col1Width, y: y), withAttributes: headerAttr)
            "Price".draw(at: CGPoint(x: margin + col1Width + col2Width, y: y), withAttributes: headerAttr)
            "Total".draw(at: CGPoint(x: margin + col1Width + col2Width + col3Width, y: y), withAttributes: headerAttr)
            y += 28

            for item in items {
                (item.name as NSString).draw(
                    at: CGPoint(x: margin, y: y),
                    withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
                )
                let qtyStr = item.quantity == floor(item.quantity) ? "\(Int(item.quantity))" : String(item.quantity)
                (qtyStr as NSString).draw(
                    at: CGPoint(x: margin + col1Width, y: y),
                    withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
                )
                (formatCurrency(item.pricePerUnit) as NSString).draw(
                    at: CGPoint(x: margin + col1Width + col2Width, y: y),
                    withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
                )
                (formatCurrency(item.total) as NSString).draw(
                    at: CGPoint(x: margin + col1Width + col2Width + col3Width, y: y),
                    withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
                )
                y += 24
            }

            y += 20

            ("Subtotal: " + formatCurrency(estimate.subtotal) as NSString).draw(
                at: CGPoint(x: margin + maxWidth - 150, y: y),
                withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
            )
            y += 24

            if estimate.taxEnabled {
                ("Tax: " + formatCurrency(estimate.tax) as NSString).draw(
                    at: CGPoint(x: margin + maxWidth - 150, y: y),
                    withAttributes: [.font: bodyFont, .foregroundColor: UIColor.black]
                )
                y += 24
            }

            let totalAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            ("TOTAL: " + formatCurrency(estimate.total) as NSString).draw(
                at: CGPoint(x: margin + maxWidth - 150, y: y),
                withAttributes: totalAttr
            )
        }

        return data
    }

    private static func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}
