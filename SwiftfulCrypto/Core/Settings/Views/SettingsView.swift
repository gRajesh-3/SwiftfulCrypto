//
//  SettingsView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 25/12/25.
//

import SwiftUI

struct SettingsView: View {
    private let sourceCodeURL = URL(string: "https://github.com/gRajesh-3")!
    private let coinGeckoURL = URL(string: "https://www.coingecko.com/")!
    private let portfolioURL = URL(string: "https://code-with-rajesh.netlify.app/")!
    private let defaultURL = URL(string: "https://www.google.com")!
    
    var body: some View {
        NavigationStack {
            ZStack {
                // background layer
                Color.theme.background
                    .ignoresSafeArea()
                
                // content layer
                List {
                    applicationSection
                        .listRowBackground(Color.theme.background.opacity(0.5))
                    coinGeckoSection
                        .listRowBackground(Color.theme.background.opacity(0.5))
                    aboutSection
                        .listRowBackground(Color.theme.background.opacity(0.5))
                    contentSection
                        .listRowBackground(Color.theme.background.opacity(0.5))
                }
            }
            .font(.headline)
            .tint(.blue)
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    XMarkButton()
                }
            }
        }
    }
}

extension SettingsView {
    var applicationSection: some View {
        Section {
            VStack(alignment: .leading) {
                Image(.logo)
                    .resizable()
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Text("This app displays all the different crypto coins price and statistics details. It uses MVVM Architecture, Combine and Coredata!")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.theme.accent)
            }
            .padding(.vertical)
            
            Link("Source Code", destination: sourceCodeURL)
        } header: {
            Text("Application")
        }
    }
    
    var coinGeckoSection: some View {
        Section {
            VStack(alignment: .leading) {
                Image(.coingecko)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Text("This app uses Coin Gecko API to display the prices and statistics details for each of the crypto coins. Prices may be slightly delayed.")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.theme.accent)
            }
            .padding(.vertical)
            
            Link("Website", destination: coinGeckoURL)
        } header: {
            Text("Coin Gecko")
        }
    }
    
    var aboutSection: some View {
        Section {
            VStack(alignment: .leading) {
                Text("I am a passionate Senior iOS Developer who developed this app using SwiftUI. This app benefits from multithreading, a publisher–subscriber architecture, and data persistence.")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.theme.accent)
            }
            .padding(.vertical)
            
            Link("Portfolio", destination: portfolioURL)
        } header: {
            Text("Developer")
        }
    }
    
    var contentSection: some View {
        Section(header: Text("Important Links")) {
            Link("Terms of Service", destination: defaultURL)
            Link("Privacy Policy", destination: defaultURL)
            Link("Company Website", destination: defaultURL)
            Link("Learn More", destination: defaultURL)
        }
    }
}

#Preview {
    SettingsView()
}
