//
//  HomeView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 13/09/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var vm: HomeViewModel
    @EnvironmentObject private var coordinator: NavigationCoordinator
    @State private var showPortfolio: Bool = false // animate to right
    @State private var modalRoute: ModalRoute? = nil // launches modal
    
    var body: some View {
        ZStack {
            // background layer
            Color.theme.background
                .ignoresSafeArea()
            
            // content layer
            VStack {
                homeHeader
                HomeStatsView(showPortfolio: $showPortfolio)
                SearchBarView(searchText: $vm.searchText)
                
                columnTitles
                
                if !showPortfolio {
                    ZStack {
                        if vm.allCoins.isEmpty {
                            if vm.searchText.isEmpty {
                                allCoinsEmptyText
                            } else {
                                notFoundText
                            }
                        } else {
                            allCoinsList
                        }
                    }
                    .transition(.move(edge: .leading))
                } else {
                    ZStack {
                        if vm.portfolioCoins.isEmpty {
                            if vm.searchText.isEmpty {
                                portfolioCoinsEmptyText
                            } else {
                                notFoundText
                            }
                        } else {
                            portfolioCoinsList
                        }
                    }
                    .transition(.move(edge: .trailing))
                }
                
                Spacer(minLength: 0) // telling spacer to not take space when we have more content
            }
        }
        .sheet(item: $modalRoute, content: { route in
            switch route {
            case .editPortfolio:
                PortfolioView()
                    .environmentObject(vm)
            case .settings:
                SettingsView()
            }
        })
        .refreshable {
            vm.refreshData()
        }
    }
}

extension HomeView {
    var homeHeader: some View {
        HStack {
            CircleButtonView(imageName: showPortfolio ? "plus" : "info")
                .animation(.none, value: showPortfolio)
                .onTapGesture {
                    if showPortfolio {
                        modalRoute = .editPortfolio
                    } else {
                        modalRoute = .settings
                    }
                }
                .background(
                    CircleButtonAnimationView(showAnimation: showPortfolio)
                )
            
            Spacer()
            
            Text(showPortfolio ? "Portfolio" : "Live Prices")
                .font(.headline)
                .fontWeight(.heavy)
                .foregroundStyle(Color.theme.accent)
                .animation(.none, value: showPortfolio)
            
            Spacer()
            
            CircleButtonView(imageName: "chevron.right")
                .rotationEffect(Angle(degrees: showPortfolio ? 180 : 0))
                .onTapGesture {
                    withAnimation(.spring()) {
                        showPortfolio.toggle()
                    }
                }
        }
        .padding(.horizontal)
    }
    
    var columnTitles: some View {
        HStack {
            HStack(spacing: 4.0) {
                Text("Coin")
                Image(systemName: "chevron.down")
                    .opacity(vm.sortBy == .rank || vm.sortBy == .rankReversed ? 1.0 : 0)
                    .rotationEffect(Angle(degrees: vm.sortBy == .rank ? 0 : 180))
            }
            .onTapGesture {
                withAnimation(.linear) {
                    vm.sortBy = vm.sortBy == .rank ? .rankReversed : .rank
                }
            }
            
            Spacer()
            
            if showPortfolio {
                HStack(spacing: 4.0) {
                    Text("Holdings")
                    Image(systemName: "chevron.down")
                        .opacity(vm.sortBy == .holdings || vm.sortBy == .holdingsReversed ? 1.0 : 0)
                        .rotationEffect(Angle(degrees: vm.sortBy == .holdings ? 0 : 180))
                }
                .onTapGesture {
                    withAnimation(.linear) {
                        vm.sortBy = vm.sortBy == .holdings ? .holdingsReversed : .holdings
                    }
                }
            }
            
            HStack(spacing: 4.0) {
                Text("Price")
                Image(systemName: "chevron.down")
                    .opacity(vm.sortBy == .price || vm.sortBy == .priceReversed ? 1.0 : 0)
                    .rotationEffect(Angle(degrees: vm.sortBy == .price ? 0 : 180))
            }
                // .frame(width: view.window?.windowScene?.screen.bounds.width)
            .frame(width: UIScreen.main.bounds.width / 3, alignment: .trailing)
            .onTapGesture {
                withAnimation(.linear) {
                    vm.sortBy = vm.sortBy == .price ? .priceReversed : .price
                }
            }
            
            Button {
                withAnimation(.linear(duration: 2.0)) {
                    vm.refreshData()
                }
            } label: {
                Image(systemName: "goforward")
            }
            .rotationEffect(Angle(degrees: vm.isLoading ? 360 : 0))
        }
        .font(.caption)
        .foregroundStyle(Color.theme.secondaryText)
        .padding(.horizontal, 10)
    }
    
    var allCoinsList: some View {
        List {
            ForEach(vm.allCoins) { coin in
                CoinRowView(coin: coin, showCenterColumn: false)
                    .listRowBackground(Color.theme.background)
                    .listRowInsets(.init(top: 10, leading: 0, bottom: 10, trailing: 10))
                    .onTapGesture {
                        coordinator.push(.detail(coin))
                    }
            }
        }
        .listStyle(.plain)
    }
    
    var allCoinsEmptyText: some View {
        ContentUnavailableView(
            "No Data Available",
            systemImage: "tray",
            description: Text("There’s nothing to display right now.")
        )
    }
    
    var notFoundText: some View {
        ContentUnavailableView.search
    }
    
    var portfolioCoinsList: some View {
        List {
            ForEach(vm.portfolioCoins) { coin in
                CoinRowView(coin: coin, showCenterColumn: true)
                    .listRowBackground(Color.theme.background)
                    .listRowInsets(.init(top: 10, leading: 0, bottom: 10, trailing: 10))
                    .onTapGesture {
                        coordinator.push(.detail(coin))
                    }
            }
        }
        .listStyle(.plain)
    }
    
    var portfolioCoinsEmptyText: some View {
        ContentUnavailableView(
            "No Data Available",
            systemImage: "tray",
            description: Text("There’s nothing to display right now.")
        )
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .toolbarVisibility(.hidden, for: .navigationBar)
    }
    .environmentObject(DeveloperPreview.instance.homeVM)
    .environmentObject(DeveloperPreview.instance.coordinator)
}
