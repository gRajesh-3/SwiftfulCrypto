//
//  DetailViewModel.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 17/12/25.
//

import Foundation
import Combine

class DetailViewModel: ObservableObject {
    @Published var overviewStatistics: [StatisticsModel] = []
    @Published var additionalDetailsStatistics: [StatisticsModel] = []
    @Published var coinDescription: String? = nil
    @Published var websiteURL: String? = nil
    @Published var redditURL: String? = nil
    private let coin: CoinModel
    
    private let coinDetailService: CoinDetailDataService
    private var cancellables = Set<AnyCancellable>()
    
    init(coin: CoinModel) {
        self.coin = coin
        coinDetailService = CoinDetailDataService(coin: coin)
        addSubscriptions()
    }
    
    private func addSubscriptions() {
        coinDetailService.$coinDetails
            .map(mapDataToStatistics)
            .sink { [weak self] returnedStatistics in
                guard let self else { return }
                self.overviewStatistics = returnedStatistics.overview
                self.additionalDetailsStatistics = returnedStatistics.additionalDetails
            }
            .store(in: &cancellables)
        
        coinDetailService.$coinDetails
            .sink { [weak self] returnedCoinDetail in
                guard let self else { return }
                
                coinDescription = returnedCoinDetail?.descriptionWithoutHTMLOccurences
                websiteURL = returnedCoinDetail?.links?.homepage?.first
                redditURL = returnedCoinDetail?.links?.subredditURL
            }
            .store(in: &cancellables)
    }
}

extension DetailViewModel {
    private func mapDataToStatistics(coinDetailModel: CoinDetailModel?) -> (overview: [StatisticsModel], additionalDetails: [StatisticsModel]) {
        let overview = getOverviewDetails()
        let additionalDetails = getAdditionalDetails(coinDetailModel: coinDetailModel)
        return (overview, additionalDetails)
    }
    
    private func getOverviewDetails() -> [StatisticsModel] {
        let price = coin.currentPrice.asCurrencyWith6DecimalDigits()
        let pricePercentChange = coin.priceChangePercentage24H
        let priceStat = StatisticsModel(title: "Current Price", value: price, percentageChange: pricePercentChange)
        
        let marketCap = "$" + (coin.marketCap?.formattedWithAbbreviations() ?? "")
        let marketCapPercentChange = coin.marketCapChangePercentage24H
        let marketCapStat = StatisticsModel(title: "Market Capitalization", value: marketCap, percentageChange: marketCapPercentChange)
        
        let rank = "\(coin.rank)"
        let rankStat = StatisticsModel(title: "Rank", value: rank)
                
        let volume = "$" + (coin.totalVolume?.formattedWithAbbreviations() ?? "")
        let volumeStat = StatisticsModel(title: "Volume", value: volume)
        
        let overviewArray: [StatisticsModel] = [
            priceStat, marketCapStat, rankStat, volumeStat
        ]
        return overviewArray
    }
    
    private func getAdditionalDetails(coinDetailModel: CoinDetailModel?) -> [StatisticsModel] {
        let high = coin.high24H?.asCurrencyWith6DecimalDigits() ?? "n/a"
        let highStat = StatisticsModel(title: "24h High", value: high)
        
        let low = coin.low24H?.asCurrencyWith6DecimalDigits() ?? "n/a"
        let lowStat = StatisticsModel(title: "24h Low", value: low)
        
        let priceChange = coin.priceChange24H?.asCurrencyWith6DecimalDigits() ?? "n/a"
        let pricePercentChange = coin.priceChangePercentage24H
        let priceChangeStat = StatisticsModel(title: "24h Price Change", value: priceChange, percentageChange: pricePercentChange)
        
        let marketCapChange = "$" + (coin.marketCapChange24H?.formattedWithAbbreviations() ?? "")
        let marketCapPercentChange = coin.marketCapChangePercentage24H
        let marketCapChangeStat = StatisticsModel(title: "24h Market Cap Change", value: marketCapChange, percentageChange: marketCapPercentChange)
        
        let blockTime = coinDetailModel?.blockTimeInMinutes ?? 0
        let blockTimeString = blockTime == 0 ? "n/a" : "\(blockTime)"
        let blockStat = StatisticsModel(title: "Block Time", value: blockTimeString)
        
        let hashing = coinDetailModel?.hashingAlgorithm ?? "n/a"
        let hashingStat = StatisticsModel(title: "Hashing Algorithm", value: hashing)
        
        let additionalArray: [StatisticsModel] = [
            highStat, lowStat, priceChangeStat, marketCapChangeStat, blockStat, hashingStat
        ]
        return additionalArray
    }
}
