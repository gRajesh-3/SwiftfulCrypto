//
//  HomeViewModel.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 15/09/25.
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    @Published var allCoins: [CoinModel] = []
    @Published var portfolioCoins: [CoinModel] = []
    @Published var statistics: [StatisticsModel] = []
    @Published var sortBy: SortOption = .holdings
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false
    
    private let coinDataService = CoinDataService()
    private let marketDataService = MarketDataService()
    private let portfolioDataService = PortfolioDataService()
    private var cancellables = Set<AnyCancellable>()
    
    enum SortOption {
        case rank, rankReversed, holdings, holdingsReversed, price, priceReversed
    }
    
    init() {
        addSubscriptions()
    }
    
    private func addSubscriptions() {
        $searchText
            .combineLatest(coinDataService.$allCoins, $sortBy)
            .debounce(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .map(filterCoinsAndSort)
            .sink { [weak self] returnedCoins in
                self?.allCoins = returnedCoins
            }
            .store(in: &cancellables)
        
        $allCoins
            .combineLatest(portfolioDataService.$portfolioData)
            .map(mapPortfolioData)
            .sink { [weak self] returnedPortfolioData in
                guard let self else { return }
                portfolioCoins = sortCoinsByHoldingsIfNeeded(coins: returnedPortfolioData)
            }
            .store(in: &cancellables)
        
        marketDataService.$marketData
            .combineLatest($portfolioCoins)
            .map(mapGlobalMarketData)
            .sink { [weak self] returnedStats in
                self?.statistics = returnedStats
            }
            .store(in: &cancellables)
        
        coinDataService.$isLoading
            .combineLatest(marketDataService.$isLoading)
            .map { $0 || $1 }
            .sink { [weak self] isLoading in
                self?.isLoading = isLoading
            }
            .store(in: &cancellables)
    }
    
    func updateHoldings(coin: CoinModel, holdings: Double) {
        portfolioDataService.updateHoldings(coin: coin, holdings: holdings)
    }
    
    func refreshData() {
        coinDataService.downloadData()
        marketDataService.getData()
    }
}

// MARK: Helper Functions
extension HomeViewModel {
    private func filterCoinsAndSort(text: String, coins: [CoinModel], sortBy: SortOption) -> [CoinModel] {
        let filteredCoins = filterCoins(text: text, coins: coins)
        let sortedCoins = sortCoins(sortBy: sortBy, coins: filteredCoins)
        
        return sortedCoins
    }
    
    private func filterCoins(text: String, coins: [CoinModel]) -> [CoinModel] {
        guard !text.isEmpty else { return coins }
        
        let lowercased = text.lowercased()
        return coins.filter { coin in
            return coin.id.lowercased().contains(lowercased) ||
                coin.symbol.lowercased().contains(lowercased) ||
                coin.name.lowercased().contains(lowercased)
        }
    }
    
    private func sortCoins(sortBy: SortOption, coins: [CoinModel]) -> [CoinModel] {
        switch sortBy {
        case .rank, .holdings:
            return coins.sorted(by: { $0.rank < $1.rank })
        case .rankReversed, .holdingsReversed:
            return coins.sorted(by: { $0.rank > $1.rank })
        case .price:
            return coins.sorted(by: { $0.currentPrice < $1.currentPrice })
        case .priceReversed:
            return coins.sorted(by: { $0.currentPrice > $1.currentPrice })
        }
    }
    
    private func sortCoinsByHoldingsIfNeeded(coins: [CoinModel]) -> [CoinModel] {
        switch sortBy {
        case .holdings:
            return coins.sorted(by: { $0.currentHoldingsValue < $1.currentHoldingsValue })
        case .holdingsReversed:
            return coins.sorted(by: { $0.currentHoldingsValue > $1.currentHoldingsValue })
        default:
            return coins
        }
    }
    
    private func mapGlobalMarketData(marketDataModel: MarketDataModel?, portfolioData: [CoinModel]) -> [StatisticsModel] {
        var stats: [StatisticsModel] = []
            
        guard let data = marketDataModel else {
            return stats
        }
        
        let marketCap = StatisticsModel(title: "Market Cap", value: data.marketCap, percentageChange: data.marketCapChangePercentage24HUsd)
        let volume = StatisticsModel(title: "24h Volume", value: data.volume)
        let btcDominance = StatisticsModel(title: "BTC Dominance", value: data.btcDominance)
        
        let portfolioValue =
            portfolioCoins
                .map({ $0.currentHoldingsValue })
                .reduce(0, +)
        
        let previousValue =
            portfolioCoins
                .map { (coin) -> Double in
                    let currentValue = coin.currentHoldingsValue
                    let percentChange = coin.priceChangePercentage24H ?? 0 / 100
                    let previousValue = currentValue / (1 + percentChange)
                    return previousValue
                }
                .reduce(0, +)

        let percentageChange = ((portfolioValue - previousValue) / previousValue)
        
        let portfolio = StatisticsModel(
            title: "Portfolio Value",
            value: portfolioValue.asCurrencyWith2DecimalDigits(),
            percentageChange: percentageChange)
        
        stats.append(contentsOf: [
            marketCap,
            volume,
            btcDominance,
            portfolio
        ])
        return stats
    }
    
    private func mapPortfolioData(allCoins: [CoinModel], portfolioData: [PortfolioEntity]) -> [CoinModel] {
        return allCoins.compactMap { coin in
            guard let entity = portfolioData.first(where: { $0.coinId == coin.id }) else { return nil }
            return coin.updateHoldings(amount: entity.currentHoldings)
        }
    }
}
