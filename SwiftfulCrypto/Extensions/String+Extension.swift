//
//  String+Extension.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 25/12/25.
//

import Foundation

extension String {
    var removeHTMLOccurences: String? {
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
}
