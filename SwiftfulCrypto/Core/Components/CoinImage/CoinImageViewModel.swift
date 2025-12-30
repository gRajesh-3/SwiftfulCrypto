//
//  CoinImageViewModel.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 18/09/25.
//

import Foundation
import SwiftUI
import Combine

class CoinImageViewModel: ObservableObject {
    @Published var image: UIImage? = nil
    @Published var isLoading: Bool = false
    
    private let coin: CoinModel
    private let dataService: CoinImageDataService
    private var subscriptions = Set<AnyCancellable>()
    
    init(coin: CoinModel) {
        self.coin = coin
        dataService = CoinImageDataService(coin: coin)
        
        addSubscriptions()
    }
    
    private func addSubscriptions() {
        isLoading = true
        dataService.$image
            .sink(receiveCompletion: { [weak self] _ in
                self?.isLoading = false
            }, receiveValue: { [weak self] returnedImage in
                self?.image = returnedImage
            })
            .store(in: &subscriptions)
    }
}
