//
//  CoreData Manager.swift
//  TestMornhouse
//
//  Created by natautsu on 10.09.2025.
//

import Foundation
import CoreData

final class PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    private init(inMemory: Bool = false) {
        let model = Self.makeModel()
        container = NSPersistentContainer(name: "NumberFactsModel", managedObjectModel: model)
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unresolved error loading persistent stores: \(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        
        let entity = NSEntityDescription()
        entity.name = "FactEntity"
        entity.managedObjectClassName = "NSManagedObject"
        
        let numberAttr = NSAttributeDescription()
        numberAttr.name = "number"
        numberAttr.attributeType = .integer64AttributeType
        numberAttr.isOptional = false
        
        let previewAttr = NSAttributeDescription()
        previewAttr.name = "preview"
        previewAttr.attributeType = .stringAttributeType
        previewAttr.isOptional = true
        
        let fullTextAttr = NSAttributeDescription()
        fullTextAttr.name = "fullText"
        fullTextAttr.attributeType = .stringAttributeType
        fullTextAttr.isOptional = true
        
        let dateAttr = NSAttributeDescription()
        dateAttr.name = "timestamp"
        dateAttr.attributeType = .dateAttributeType
        dateAttr.isOptional = false
        
        entity.properties = [numberAttr, previewAttr, fullTextAttr, dateAttr]
        model.entities = [entity]
        return model
    }
}

final class CoreDataManager {
    static let shared = CoreDataManager()
    private let context: NSManagedObjectContext
    
    private init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }
    
    func saveFact(number: Int, preview: String, fullText: String) throws {
        let entity = NSEntityDescription.entity(forEntityName: "FactEntity", in: context)!
        let obj = NSManagedObject(entity: entity, insertInto: context)
        obj.setValue(Int64(number), forKey: "number")
        obj.setValue(preview, forKey: "preview")
        obj.setValue(fullText, forKey: "fullText")
        obj.setValue(Date(), forKey: "timestamp")
        try context.save()
    }
    
    func fetchHistory(limit: Int = 100) throws -> [FactItem] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "FactEntity")
        let sort = NSSortDescriptor(key: "timestamp", ascending: false)
        request.sortDescriptors = [sort]
        request.fetchLimit = limit
        let results = try context.fetch(request)
        return results.map { mo in
            let num = mo.value(forKey: "number") as? Int64 ?? 0
            let preview = mo.value(forKey: "preview") as? String ?? ""
            let full = mo.value(forKey: "fullText") as? String ?? ""
            let ts = mo.value(forKey: "timestamp") as? Date ?? Date()
            return FactItem(id: UUID(), number: Int(num), preview: preview, fullText: full, timestamp: ts)
        }
    }
}

struct FactItem: Identifiable, Equatable {
    let id: UUID
    let number: Int
    let preview: String
    let fullText: String
    let timestamp: Date
}
