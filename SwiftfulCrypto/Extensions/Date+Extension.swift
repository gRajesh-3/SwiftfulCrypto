//
//  Date+Extension.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 21/12/25.
//

import Foundation

extension Date {
    // "2021-03-13T20:49:26.606Z"
    init(dateString: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        let date = formatter.date(from: dateString) ?? Date()
        self.init(timeInterval: 0, since: date)
    }
}
