//
//  PortfolioView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 10/12/25.
//

import SwiftUI

struct PortfolioView: View {
    @EnvironmentObject private var vm: HomeViewModel
    @State var selectedCoin: CoinModel? = nil
    @State var quantity: String = ""
    @State var savedCoin: Bool = false
    
    var selectedCoinHoldings: Double {
        guard
            let portfolioCoin = vm.portfolioCoins.first(where: { $0.id == selectedCoin?.id }),
            let holdings = portfolioCoin.currentHoldings else {
            return 0.0
        }
        return holdings
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    SearchBarView(searchText: $vm.searchText)
                    
                    ZStack {
                        if hasNoCoinsToDisplay {
                            emptyText
                        } else {
                            coinList
                        }                        
                    }
                    
                    if let selectedCoin {
                        selectedCoinDetailSection(selectedCoin: selectedCoin)
                    }
                }
            }
            .onChange(of: vm.searchText, { _, newValue in
                if newValue == "" {
                    removeSelections()
                }
            })
            .background(
                Color.theme.background
                    .ignoresSafeArea()
            )
            .navigationTitle("Edit Portfolio")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    XMarkButton()
                }

                ToolbarItem(placement: .topBarTrailing, content: trailingNavContents)
            }
        }
    }
}

#Preview {
    PortfolioView()
        .environmentObject(DeveloperPreview.instance.homeVM)
}

extension PortfolioView {
    private var hasNoCoinsToDisplay: Bool {
        vm.searchText.isEmpty ? vm.portfolioCoins.isEmpty : vm.allCoins.isEmpty
    }
    
    private var emptyText: some View {
        ContentUnavailableView(
            "No Data Available",
            systemImage: "tray",
            description: Text("There’s nothing to display right now.")
        )
    }
    
    private var coinList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 10) {
                ForEach(vm.searchText.isEmpty ? vm.portfolioCoins : vm.allCoins) { coin in
                    CoinListItemView(coin: coin)
                        .frame(width: 75)
                        .padding(4)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(coin == selectedCoin ? Color.theme.green : .clear, lineWidth: 2)
                        )
                        .padding(.vertical, 10)
                        .onTapGesture {
                            withAnimation(.easeIn) {
                                updateSelectedCoin(coin: coin)
                            }
                        }
                }
            }
            .padding(.leading)
        }
    }
    
    private func selectedCoinDetailSection(selectedCoin: CoinModel) -> some View {
        VStack(spacing: 20) {
            HStack {
                Text("Current price of \(selectedCoin.symbol.uppercased()):")
                Spacer()
                Text(selectedCoin.currentPrice.asCurrencyWith2DecimalDigits())
            }
            Divider()
            HStack {
                Text("Amount Holding:")
                Spacer()
                TextField("Ex: 1.4", text: $quantity)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            Divider()
            HStack {
                Text("Current Value:")
                Spacer()
                Text(getCurrentValue().asCurrencyWith2DecimalDigits())
            }
        }
        .padding()
        .font(.headline)
        .animation(.none, value: selectedCoin)
    }
    
    private func trailingNavContents() -> some View {
        HStack {
            Image(systemName: "checkmark")
                .opacity(savedCoin ? 1 : 0)
            
            Button {
                saveCoinToPortfolio()
            } label: {
                Text("Save".uppercased())
            }
            .opacity(selectedCoin != nil && quantity != "" && selectedCoinHoldings != Double(quantity) ? 1 : 0)
        }
    }
}

// MARK: Helper Functions
extension PortfolioView {
    private func saveCoinToPortfolio() {
        guard
            let selectedCoin,
            let holdings = Double(quantity)
        else { return }
        
        // Store to user portfolio in coredata
        vm.updateHoldings(coin: selectedCoin, holdings: holdings)
        
        // Remove selections
        withAnimation(.easeIn) {
            removeSelections()
            savedCoin = true
        }
        
        // hide keyboard
        UIApplication.shared.endEditing()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation(.easeIn) {
                savedCoin = false
            }
        }
    }
    
    private func getCurrentValue() -> Double {
        guard let holdings = Double(quantity) else { return 0 }
        
        return holdings * (selectedCoin?.currentPrice ?? 0)
    }
    
    private func updateSelectedCoin(coin: CoinModel) {
        selectedCoin = coin
        
        if selectedCoinHoldings > 0 {
            quantity = "\(selectedCoinHoldings)"
        } else {
            quantity = ""
        }
    }
    
    private func removeSelections() {
        selectedCoin = nil
        quantity = ""
        vm.searchText = ""
    }
}
