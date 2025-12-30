//
//  LaunchView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 26/12/25.
//

import SwiftUI

struct LaunchView: View {
    @State var showLoadingText: Bool = false
    @State var loadingText: [String] = "Loading your portfolio...".map { String($0) }
    @State var currentIndex: Int = 0
    @State var loop: Int = 0
    @Binding var showLaunchView: Bool
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    
    var body: some View {
        ZStack {
            Color.launch.background
                .ignoresSafeArea()
            
            Image(.logoTransparent)
                .resizable()
                .frame(width: 100, height: 100)
            
            ZStack {
                if showLoadingText {
                    HStack(spacing: 0) {
                        ForEach(Array(loadingText.enumerated()), id: \.offset) { index, char in
                            Text(char)
                                .font(.headline)
                                .fontWeight(.heavy)
                                .foregroundColor(Color.launch.accent)
                                .offset(y: index == currentIndex ? -5 : 0)
                        }
                    }
                    .transition(AnyTransition.scale.animation(.easeInOut))
                }
            }
            .offset(y: 70)
        }
        .onAppear {
            showLoadingText.toggle()
        }
        .onReceive(timer) { _ in
            withAnimation(.spring()) {
                if currentIndex < loadingText.count - 1 {
                    currentIndex += 1
                } else {
                    currentIndex = 0
                    loop += 1
                    
                    if loop >= 2 {
                        showLaunchView = false
                    }
                }
            }
        }
    }
}

#Preview {
    LaunchView(showLaunchView: .constant(true))
}
