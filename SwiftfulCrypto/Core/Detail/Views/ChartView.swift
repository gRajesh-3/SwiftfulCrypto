//
//  ChartView.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 20/12/25.
//

import SwiftUI
import Charts

struct ChartData: Identifiable {
    let id = UUID()
    let date: Date
    let price: Double
}

struct ChartView: View {

    @State private var prices: [ChartData]
    @State private var revealProgress: CGFloat = 0

    private let calendar = Calendar.current
    private let startDate: Date
    private let endDate: Date
    private let lowerBound: Double
    private let upperBound: Double
    private let color: Color

    init(coin: CoinModel) {
        let rawPrices = coin.sparklineIn7D?.price ?? []
        
        let count = rawPrices.count
        let endDate = Date(dateString: coin.lastUpdated ?? "")
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: endDate) ?? Date()
        
        // map prices to ChartData using local variable
        let mappedPrices: [ChartData] = rawPrices.enumerated().map { index, value in
            let progress = count > 1 ? Double(index) / Double(count - 1) : 0
            let timeInterval = endDate.timeIntervalSince(startDate) * progress
            let date = startDate.addingTimeInterval(timeInterval)
            return ChartData(date: date, price: value)
        }

        // calculate bounds using the mapped prices
        let pricesValues = mappedPrices.map { $0.price }
        let minY = pricesValues.min() ?? 0
        let maxY = pricesValues.max() ?? 0
        let padding = max((maxY - minY) * 0.1, 1)
        let lowerBound = CGFloat(minY - padding)
        let upperBound = CGFloat(maxY + padding)
        
        //
        let firstPrice = rawPrices.first ?? 0
        let lastPrice = rawPrices.last ?? 0

        // finally assign to self
        self.prices = mappedPrices
        self.startDate = startDate
        self.endDate = endDate
        self.lowerBound = lowerBound
        self.upperBound = upperBound
        self.color = lastPrice > firstPrice ? Color.theme.green : Color.theme.red
    }

    var body: some View {
        Chart(prices) { item in
            LineMark(
                x: .value("Date", item.date),
                y: .value("Price", item.price)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(color)
            .shadow(color: color, radius: 10, x: 0, y: 10)
            .shadow(color: color.opacity(0.5), radius: 10, x: 0, y: 20)
            .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 30)
            .shadow(color: color.opacity(0.1), radius: 10, x: 0, y: 40)
        }
        .chartYScale(domain: lowerBound...upperBound)
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                if let price = value.as(Double.self) {
                    AxisValueLabel(price.formattedWithAbbreviations())
                }
            }
        }
        .chartXScale(domain: startDate...endDate)
        .chartXAxis {
            let middleDate = calendar.date(byAdding: .day, value: 3, to: startDate) ?? Date()
            let endMinus1Date = calendar.date(byAdding: .day, value: -1, to: endDate) ?? Date()
            AxisMarks(values: [startDate, middleDate, endMinus1Date, endDate]) { date in
                AxisValueLabel(format: .dateTime.day().month())
            }
        }
        .chartPlotStyle { plotArea in
            plotArea.mask(
                Rectangle()
                    .scaleEffect(x: revealProgress, y: 1, anchor: .leading)
            )
        }
        .frame(height: 300)
        .onAppear {
            revealProgress = 0
            withAnimation(.easeOut(duration: 1.4)) {
                revealProgress = 1
            }
        }
    }
}

#Preview {
    ChartView(coin: DeveloperPreview.instance.coin)
}
