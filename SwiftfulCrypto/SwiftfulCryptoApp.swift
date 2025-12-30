//
//  SwiftfulCryptoApp.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 11/09/25.
//

import SwiftUI

@main
struct SwiftfulCryptoApp: App {
    @StateObject private var vm = HomeViewModel()
    @StateObject private var coordinator = NavigationCoordinator()
    @State var showLaunchView: Bool = true
    
    init() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor(Color.theme.accent)]
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor(Color.theme.accent)]
        UINavigationBar.appearance().tintColor = UIColor(Color.theme.accent)
        UITableView.appearance().backgroundColor = .clear
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                NavigationStack(path: $coordinator.path) {
                    HomeView()
                        .navigationDestination(for: AppRoute.self, destination: { route in
                            switch route {
                            case .detail(let coin):
                                DetailView(coin: coin)
                            }
                        })
                        .toolbarVisibility(.hidden, for: .navigationBar)
                }
                .environmentObject(vm)
                .environmentObject(coordinator)
                
                ZStack {
                    if showLaunchView {
                        LaunchView(showLaunchView: $showLaunchView)
                            .transition(AnyTransition.move(edge: .leading))
                    }
                }
                .zIndex(2.0)
            }
        }
    }
}
