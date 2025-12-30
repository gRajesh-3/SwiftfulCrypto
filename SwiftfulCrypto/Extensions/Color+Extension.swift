//
//  Color+Extension.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 11/09/25.
//

import SwiftUI

extension Color {
    static let theme = ColorTheme()
    static let launch = LaunchTheme()
}

struct ColorTheme {
    let accent = Color(.accent)
    let background = Color(.customBackground)
    let green = Color(.customGreen)
    let red = Color(.customRed)
    let secondaryText = Color(.customSecondaryText)
}

struct LaunchTheme {
    let accent = Color(.launchAccent)
    let background = Color(.launchBackground)
}
