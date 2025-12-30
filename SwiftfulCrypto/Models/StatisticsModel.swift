//
//  StatisticsModel.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 24/09/25.
//

import Foundation

struct StatisticsModel: Identifiable {
    let id = UUID().uuidString
    let title: String
    let value: String
    let percentageChange: Double?
    
    init(title: String, value: String, percentageChange: Double? = nil) {
        self.title = title
        self.value = value
        self.percentageChange = percentageChange
    }
}
