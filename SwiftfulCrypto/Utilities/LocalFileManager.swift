//
//  LocalFileManager.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 19/09/25.
//

import Foundation
import SwiftUI

class LocalFileManager {
    static let shared = LocalFileManager()
    
    private init() {}
    
    func save(_ image: UIImage, named imageName: String, in folderName: String) {
        
        // create folder
        createFolderIfNeeded(for: folderName)
        
        // get Image Path
        guard
            let data = image.pngData(),
            let url = getImagePath(for: imageName, and: folderName)
        else { return }
        
        do {
            try data.write(to: url)
        } catch {
            print("Error saving image. ImageName: \(imageName). \(error.localizedDescription)")
        }
    }
    
    func getImage(named imageName: String, in folderName: String) -> UIImage? {
        guard
            let imagePath = getImagePath(for: imageName, and: folderName),
            FileManager.default.fileExists(atPath: imagePath.path()) else {
            return nil
        }
        
        return UIImage(contentsOfFile: imagePath.path())
    }
    
    private func createFolderIfNeeded(for folderName: String) {
        guard let folderPath = getFolderPath(for: folderName) else { return }
        
        if !FileManager.default.fileExists(atPath: folderPath.path()) {
            do {
                try FileManager.default.createDirectory(at: folderPath, withIntermediateDirectories: true)
            } catch {
                print("Error creating folder. FolderName: \(folderName). \(error.localizedDescription)")
            }
        }
    }
    
    // .../.../caches/folderName
    private func getFolderPath(for folderName: String) -> URL? {
        guard let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return nil }
        return cachesDirectory.appending(path: folderName)
    }
    
    // .../.../caches/folderName/imageName
    private func getImagePath(for imageName: String, and folderName: String) -> URL? {
        guard let folderPath = getFolderPath(for: folderName) else { return nil }
        return folderPath.appending(path: "\(imageName).png")
    }
}
