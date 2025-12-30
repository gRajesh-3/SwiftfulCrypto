//
//  CircleButtonView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 13/09/25.
//

import SwiftUI

struct CircleButtonView: View {
    let imageName: String
    
    var body: some View {
        Image(systemName: imageName)
            .font(.headline)
            .foregroundStyle(Color.theme.accent)
            .frame(width: 50, height: 50)
            .background(
                Circle()
                    .fill(Color.theme.background)
            )
            .shadow(
                color: Color.theme.accent.opacity(0.25),
                radius: 10, x: 0, y: 0)
            .padding()
    }
}

#Preview("Light Mode", traits: .sizeThatFitsLayout) {
    CircleButtonView(imageName: "heart.fill")
        .preferredColorScheme(.light)
}

#Preview("Dark Mode", traits: .sizeThatFitsLayout) {
    CircleButtonView(imageName: "heart.fill")
        .preferredColorScheme(.dark)
}
