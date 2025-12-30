//
//  Double+Extension.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 14/09/25.
//

import Foundation

extension Double {
    
    /// Formatter to convert Double to Currency with 2 decimal places
    /// ```
    /// Convert 1234.5678 to $1,234.56
    /// Convert 0.1234567 to $0.12
    /// ```
    private var currencyFormatter2: NumberFormatter {
        let numberFormatter = NumberFormatter()
        numberFormatter.usesGroupingSeparator = true // separates number for reading in thousands, lakhs
        numberFormatter.numberStyle = .currency
        
        numberFormatter.minimumFractionDigits = 2
        numberFormatter.maximumFractionDigits = 2
        
        return numberFormatter
    }
    
    /// Formatter to convert Double to Currency as String with 2 decimal places
    /// ```
    /// Convert 1234.5678 to "$1,234.56"
    /// Convert 0.1234567 to "$0.12"
    /// ```
    func asCurrencyWith2DecimalDigits() -> String {
        let number = NSNumber(value: self)
        return currencyFormatter6.string(from: number) ?? "₹0.00"
    }
    
    /// Formatter to convert Double to Currency with 2-6 decimal places
    /// ```
    /// Convert 1234.5678 to $1,234.5678
    /// Convert 0.1234567 to $0.123456
    /// ```
    private var currencyFormatter6: NumberFormatter {
        let numberFormatter = NumberFormatter()
        numberFormatter.usesGroupingSeparator = true // separates number for reading in thousands, lakhs
        numberFormatter.numberStyle = .currency
        
        // Usually we no need to set these, they will be updated based on the region/language. setting them will cause issue to other users who resides in different region
        // numberFormatter.locale = .current -> default
        // numberFormatter.currencyCode = "USD" -> change it to "INR" to show rupee symbol
        
        numberFormatter.minimumFractionDigits = 2
        numberFormatter.maximumFractionDigits = 6
        
        return numberFormatter
    }
    
    /// Formatter to convert Double to Currency as String with 2-6 decimal places
    /// ```
    /// Convert 1234.5678 to "$1,234.5678"
    /// Convert 0.1234567 to "$0.123456"
    /// ```
    func asCurrencyWith6DecimalDigits() -> String {
        let number = NSNumber(value: self)
        return currencyFormatter6.string(from: number) ?? "₹0.00"
    }

    
    /// Convert Double to String with two decimal digits
    /// ```
    /// Convert 1.2345 to "1.23"
    /// ```
    func asNumberString() -> String {
        return String(format: "%.2f", self)
    }
    
    /// Convert Double to String with two decimal digits and %
    /// ```
    /// Convert 1.2345 to "1.23%"
    /// ```
    func asPercentString() -> String {
        return asNumberString() + "%"
    }
    
    /// Convert a Double to a String with K, M, Bn, Tr abbreviations.
    /// ```
    /// Convert 12 to 12.00
    /// Convert 1234 to 1.23K
    /// Convert 123456 to 123.45K
    /// Convert 12345678 to 12.34M
    /// Convert 1234567890 to 1.23Bn
    /// Convert 123456789012 to 123.45Bn
    /// Convert 12345678901234 to 12.34Tr
    /// ```
    func formattedWithAbbreviations() -> String {
        let num = abs(Double(self))
        let sign = (self < 0) ? "-" : ""

        switch num {
        case 1_000_000_000_000...:
            let formatted = num / 1_000_000_000_000
            let stringFormatted = formatted.asNumberString()
            return "\(sign)\(stringFormatted)Tr"
        case 1_000_000_000...:
            let formatted = num / 1_000_000_000
            let stringFormatted = formatted.asNumberString()
            return "\(sign)\(stringFormatted)Bn"
        case 1_000_000...:
            let formatted = num / 1_000_000
            let stringFormatted = formatted.asNumberString()
            return "\(sign)\(stringFormatted)M"
        case 1_000...:
            let formatted = num / 1_000
            let stringFormatted = formatted.asNumberString()
            return "\(sign)\(stringFormatted)K"
        case 0...:
            return self.asNumberString()

        default:
            return "\(sign)\(self)"
        }
    }
}
