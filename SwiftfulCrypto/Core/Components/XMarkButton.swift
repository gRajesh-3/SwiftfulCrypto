//
//  XMarkButton.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 10/12/25.
//

import SwiftUI

struct XMarkButton: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Image(systemName: "xmark")
            .font(.headline)
            .onTapGesture {
                dismiss()
            }
    }
}

#Preview {
    XMarkButton()
}
