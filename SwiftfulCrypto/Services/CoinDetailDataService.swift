//
//  CoinDetailDataService.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 17/12/25.
//

import Foundation
import Combine

// Only the classes published values being used directly in Swift UI Views,
// should be marked as Observable Object to tell Swift UI to render
// when new value is published
class CoinDetailDataService {
    
    let coin: CoinModel
    @Published var coinDetails: CoinDetailModel? = nil
    private var coinDetailsSubscription: AnyCancellable?
    
    init(coin: CoinModel) {
        self.coin = coin
        getDetails()
    }
    
    private func getDetails() {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/coins/\(coin.id)?localization=false&tickers=false&market_data=false&community_data=false&developer_data=false&sparkline=false") else { return }
        
        coinDetailsSubscription = NetworkingManager.downloadData(url: url)
            .decode(type: CoinDetailModel.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: NetworkingManager.handleCompletion) { [weak self] returnedCoinDetails in
                self?.coinDetails = returnedCoinDetails
            }
    }
}
