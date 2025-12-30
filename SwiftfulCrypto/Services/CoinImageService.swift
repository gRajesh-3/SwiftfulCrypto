//
//  CoinImageService.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 18/09/25.
//

import Foundation
import SwiftUI
import Combine

class CoinImageDataService {
    @Published var image: UIImage? = nil
    
    private let coin: CoinModel
    private let fileManager = LocalFileManager.shared
    private let folderName = "coin_images"
    private let imageName: String
    
    private var imageSubscription: AnyCancellable?
    
    init(coin: CoinModel) {
        self.coin = coin
        self.imageName = coin.id
        getImage()
    }
    
    private func getImage() {
        if let image = fileManager.getImage(named: imageName, in: folderName) {
            self.image = image
            print("Retrieved image from FileManager")
        } else {
            downloadImage()
            print("Downloaded image")
        }
    }
    
    private func downloadImage() {
        guard let url = URL(string: coin.image) else { return }
        imageSubscription = NetworkingManager.downloadData(url: url)
            .map { UIImage(data: $0) }
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: NetworkingManager.handleCompletion, receiveValue: { [weak self] returnedImage in
                guard let self, let returnedImage else { return }
                
                self.image = returnedImage
                self.fileManager.save(returnedImage, named: imageName, in: folderName)
            })
    }
}
