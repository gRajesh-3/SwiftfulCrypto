//
//  PortfolioDataService.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 11/12/25.
//

import Foundation
import CoreData

class PortfolioDataService {
    
    private let container: NSPersistentContainer
    private let containerName = "PortfolioContainer"
    private let portfolioEntityName = "PortfolioEntity"
    
    @Published var portfolioData: [PortfolioEntity] = []
    
    private var context: NSManagedObjectContext {
        container.viewContext
    }
    
    init() {
        container = NSPersistentContainer(name: containerName)
        container.loadPersistentStores { _, error in
            if let error {
                print("Error loading Persistent Container: \(error.localizedDescription)")
            }
        }
        
        getPortfolioData()
    }
    
    func updateHoldings(coin: CoinModel, holdings: Double) {
        if let entity = portfolioData.first(where: { $0.coinId == coin.id }) {
            if holdings > 0 {
                update(entity: entity, newHoldings: holdings)
            } else {
                delete(entity: entity)
            }
        } else {
            add(coin: coin, holdings: holdings)
        }
    }
    
    private func getPortfolioData() {
        let request = NSFetchRequest<PortfolioEntity>(entityName: portfolioEntityName)
        
        do {
            portfolioData = try context.fetch(request)
        } catch let error {
            print("Error loading Portfolio data: \(error.localizedDescription)")
        }
    }
    
    private func add(coin: CoinModel, holdings: Double) {
        let newCoin = PortfolioEntity(context: context)
        newCoin.coinId = coin.id
        newCoin.currentHoldings = holdings
        applyChanges()
    }
    
    private func update(entity: PortfolioEntity, newHoldings: Double) {
        entity.currentHoldings = newHoldings
        applyChanges()
    }
    
    private func delete(entity: PortfolioEntity) {
        context.delete(entity)
        applyChanges()
    }
    
    private func save() {
        do {
            try context.save()
        } catch let error {
            print("Error saving data: \(error.localizedDescription)")
        }
    }
    
    private func applyChanges() {
        save()
        getPortfolioData()
    }
}
