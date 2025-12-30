//
//  CoinRowView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 14/09/25.
//

import SwiftUI

struct CoinRowView: View {
    let coin: CoinModel
    let showCenterColumn: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            leftColumn
            
            Spacer()
            
            if showCenterColumn {
                middleColumn
            }
            rightColumn
        }
        .font(.subheadline)
        .background(Color.theme.background)
    }
}

extension CoinRowView {
    var leftColumn: some View {
        HStack(spacing: 0) {
            Text("\(coin.rank)")
                .font(.caption)
                .foregroundStyle(Color.theme.secondaryText)
                .frame(minWidth: 30)
            CoinImageView(coin: coin)
                .frame(width: 30, height: 30)
            Text(coin.symbol.uppercased())
                .font(.headline)
                .padding(.leading, 6)
                .foregroundStyle(Color.theme.accent)
        }
    }
    
    var middleColumn: some View {
        VStack(alignment: .trailing) {
            Text(coin.currentHoldingsValue.asCurrencyWith2DecimalDigits())
                .bold()
            Text((coin.currentHoldings ?? 0).asNumberString())
        }
        .foregroundStyle(Color.theme.accent)
    }
    
    var rightColumn: some View {
        VStack(alignment: .trailing) {
            Text(coin.currentPrice.asCurrencyWith6DecimalDigits())
                .bold()
                .foregroundStyle(Color.theme.accent)
            Text(coin.marketCapChangePercentage24H?.asPercentString() ?? "")
                .foregroundStyle(
                    (coin.priceChangePercentage24H ?? 0 >= 0)
                    ? Color.theme.green
                    : Color.theme.red
                )
        }
        .frame(width: UIScreen.main.bounds.width / 3, alignment: .trailing)
    }
}

struct CoinRowView_Preview: PreviewProvider {
    static var previews: some View {
        Group {
            CoinRowView(coin: dev.coin, showCenterColumn: true)
                .previewLayout(.sizeThatFits)
            CoinRowView(coin: dev.coin, showCenterColumn: true)
                .preferredColorScheme(.dark)
                .previewLayout(.sizeThatFits)
        }
    }
}
