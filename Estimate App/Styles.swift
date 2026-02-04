//
//  Styles.swift
//  Estimate App
//

import SwiftUI

struct AppStyles {
    static let titleFont = Font.system(size: 22, weight: .semibold)
    static let bodyFont = Font.system(size: 18, weight: .regular)
    static let labelFont = Font.system(size: 16, weight: .medium)
    static let largeFont = Font.system(size: 28, weight: .bold)
    static let accentColor = Color.accentColor
}

struct PrimaryButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(AppStyles.accentColor)
    }
}

extension View {
    func primaryButton() -> some View {
        modifier(PrimaryButtonStyle())
    }
}
