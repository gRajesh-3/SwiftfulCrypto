//
//  CoinDataService.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 16/09/25.
//

import Foundation
import Combine

/*
 https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=250&page=1&sparkline=true&price_change_percentage=24h
*/

class CoinDataService {
    
    @Published var allCoins: [CoinModel] = []
    @Published var isLoading: Bool = false
    private var coinSubscription: AnyCancellable?
    
    init() {
        downloadData()
    }
    
    private func buildURL() -> URL? {
        let currency = Locale.current.currency?.identifier.lowercased() ?? "inr"
        
        var components = URLComponents(string: "https://api.coingecko.com/api/v3/coins/markets")
        components?.queryItems = [
            URLQueryItem(name: "vs_currency", value: currency),
            URLQueryItem(name: "order", value: "market_cap_desc"),
            URLQueryItem(name: "per_page", value: "250"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "sparkline", value: "true"),
            URLQueryItem(name: "price_change_percentage", value: "24h")
        ]
        
        return components?.url
    }
    
    func downloadData() {
        guard let url = buildURL() else { return }
        
        isLoading = true
        coinSubscription = NetworkingManager.downloadData(url: url)
            .decode(type: [CoinModel].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                NetworkingManager.handleCompletion(completion: completion)
            }, receiveValue: { [weak self] returnedCoins in
                self?.allCoins = returnedCoins
            })
    }
}

