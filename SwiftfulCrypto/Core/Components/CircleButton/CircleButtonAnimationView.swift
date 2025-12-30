//
//  CircleButtonAnimationView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 13/09/25.
//

import SwiftUI

struct CircleButtonAnimationView: View {
    let showAnimation: Bool
    
    var body: some View {
        Circle()
            .stroke(lineWidth: 5.0)
            .scale(showAnimation ? 1 : 0)
            .opacity(showAnimation ? 0 : 1)
            .animation(showAnimation ? .easeIn(duration: 1.0) : .none, value: showAnimation)
    }
}

#Preview {
    CircleButtonAnimationView(showAnimation: true)
        .frame(width: 100, height: 100)
        .foregroundStyle(Color.theme.red)
}
