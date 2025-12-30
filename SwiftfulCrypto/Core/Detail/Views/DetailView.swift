//
//  DetailView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 13/12/25.
//

import SwiftUI

struct DetailView: View {
    @StateObject private var vm: DetailViewModel
    @State private var isExpanded: Bool = false
    private let coin: CoinModel
    
    private let columns: [GridItem] = [
        GridItem(.flexible()),
        GridItem(.flexible()),
    ]
    
    init(coin: CoinModel) {
        print("Initializing Detail View for \(coin.name)")
        _vm = StateObject(wrappedValue: DetailViewModel(coin: coin))
        self.coin = coin
    }
    
    var body: some View {
        ScrollView {
            VStack {
                ChartView(coin: coin)
                    .padding(.bottom, 20)
                
                VStack(spacing: 20) {
                    overviewTitle
                    Divider()
                    descriptionContent
                    overviewContents
                    
                    additionalDetailsTitle
                    Divider()
                    additionalDetailsContents
                    
                    VStack(alignment: .leading, spacing: 10) {
                        if
                            let websiteURLString = vm.websiteURL,
                            let websiteURL = URL(string: websiteURLString) {
                            Link("Website", destination: websiteURL)
                        }
                        
                        if
                            let redditURLString = vm.redditURL,
                            let redditURL = URL(string: redditURLString) {
                            Link("Reddit", destination: redditURL)
                        }
                    }
                    .tint(.blue)
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal)
        }
        .navigationTitle(coin.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                navbarTrailingItem
            }
        }
    }
}

extension DetailView {
    private var overviewTitle: some View {
        Text("OverView")
            .font(.title)
            .fontWeight(.bold)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var descriptionContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            if
                let description = vm.coinDescription,
                !description.isEmpty {
                
                Text(description)
                    .lineLimit(isExpanded ? nil : 3)
                    .font(.callout)
                    .foregroundStyle(Color.theme.secondaryText)
                
                Button {
                    withAnimation(.easeInOut) {
                        isExpanded.toggle()
                    }
                } label: {
                    Text(isExpanded ? "Read Less" : "Read More")
                        .underline(color: .blue)
                        .font(.caption)
                        .fontWeight(.bold)
                }
                .tint(.blue)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var additionalDetailsTitle: some View {
        Text("Additional Details")
            .font(.title)
            .fontWeight(.bold)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var overviewContents: some View {
        LazyVGrid(
            columns: columns,
            alignment: .leading,
            spacing: 30,
            pinnedViews: []) {
                ForEach(vm.overviewStatistics) { stat in
                    StatisticView(stat: stat)
                }
            }
    }
    
    private var additionalDetailsContents: some View {
        LazyVGrid(
            columns: columns,
            alignment: .leading,
            spacing: 30,
            pinnedViews: []) {
                ForEach(vm.additionalDetailsStatistics) { stat in
                    StatisticView(stat: stat)
                }
            }
    }
    
    private var navbarTrailingItem: some View {
        HStack {
            Text(coin.symbol.uppercased())
            
            CoinImageView(coin: coin)
                .frame(width: 25, height: 25)
        }
        .font(.headline)
        .foregroundStyle(Color.theme.secondaryText)
    }
}

#Preview {
    NavigationStack {
        DetailView(coin: DeveloperPreview.instance.coin)
    }
}
