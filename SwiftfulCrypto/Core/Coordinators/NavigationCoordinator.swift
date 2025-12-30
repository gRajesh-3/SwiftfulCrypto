//
//  NavigationCoordinator.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 15/12/25.
//

import SwiftUI

enum AppRoute: Hashable {
    case detail(CoinModel)
}

enum ModalRoute: Identifiable {
    case editPortfolio
    case settings
    
    var id: String {
        switch self {
        case .editPortfolio:
            return "editPortfolio"
        case .settings:
            return "settings"
        }
    }
}

class NavigationCoordinator: ObservableObject {
    @Published var path = NavigationPath()
    
    func push(_ route: AppRoute) {
        path.append(route)
    }
    
    func pop() {
        path.removeLast()
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
}
