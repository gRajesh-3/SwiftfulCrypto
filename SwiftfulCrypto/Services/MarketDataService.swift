//
//  MarketDataService.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 16/09/25.
//

import Foundation
import Combine

/*
 https://api.coingecko.com/api/v3/global
*/

class MarketDataService {
    
    @Published var marketData: MarketDataModel? = nil
    @Published var isLoading: Bool = false
    private var marketDataSubscription: AnyCancellable?
    
    init() {
        getData()
    }
    
    func getData() {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/global") else { return }
        
        isLoading = true
        marketDataSubscription = NetworkingManager.downloadData(url: url)
            .decode(type: GlobalData.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                NetworkingManager.handleCompletion(completion: completion)
            }, receiveValue: { [weak self] returnedGlobalData in
                self?.marketData = returnedGlobalData.data
                self?.marketDataSubscription?.cancel()
            })
    }
}
