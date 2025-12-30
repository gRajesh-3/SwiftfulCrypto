//
//  UIApplication+Extension.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 19/09/25.
//

import SwiftUI

extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
