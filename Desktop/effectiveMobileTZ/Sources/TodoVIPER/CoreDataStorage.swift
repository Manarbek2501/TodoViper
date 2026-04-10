@preconcurrency import Foundation
@preconcurrency import CoreData

public enum TodoCoreDataModel {
    static let entityName = "CDTodo"

    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription()
        entity.name = entityName
        entity.managedObjectClassName = "NSManagedObject"

        let id = NSAttributeDescription()
        id.name = "id"
        id.attributeType = .UUIDAttributeType
        id.isOptional = false

        let title = NSAttributeDescription()
        title.name = "title"
        title.attributeType = .stringAttributeType
        title.isOptional = false

        let details = NSAttributeDescription()
        details.name = "details"
        details.attributeType = .stringAttributeType
        details.isOptional = false

        let createdAt = NSAttributeDescription()
        createdAt.name = "createdAt"
        createdAt.attributeType = .dateAttributeType
        createdAt.isOptional = false

        let isCompleted = NSAttributeDescription()
        isCompleted.name = "isCompleted"
        isCompleted.attributeType = .booleanAttributeType
        isCompleted.isOptional = false

        entity.properties = [id, title, details, createdAt, isCompleted]
        model.entities = [entity]
        return model
    }
}

public final class CoreDataTodoStorage: TodoStorage, @unchecked Sendable {
    private let container: NSPersistentContainer
    private let context: NSManagedObjectContext

    public init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "TodoModel", managedObjectModel: TodoCoreDataModel.makeModel())
        if inMemory {
            let desc = NSPersistentStoreDescription()
            desc.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [desc]
        }

        var loadError: Error?
        container.loadPersistentStores { _, error in
            if let error {
                loadError = error
            }
        }
        if let loadError {
            fatalError("Failed to load CoreData store: \(loadError)")
        }

        context = container.newBackgroundContext()
        context.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
    }

    public func fetchAll() throws -> [TodoItem] {
        try context.performSync {
            let request = NSFetchRequest<NSManagedObject>(entityName: TodoCoreDataModel.entityName)
            request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
            return try context.fetch(request).compactMap(Self.map)
        }
    }

    public func create(_ draft: TodoDraft) throws -> TodoItem {
        try context.performSync {
            let object = NSEntityDescription.insertNewObject(forEntityName: TodoCoreDataModel.entityName, into: context)
            let created = TodoItem(title: draft.title, details: draft.details, isCompleted: draft.isCompleted)
            Self.fill(object, from: created)
            try context.save()
            return created
        }
    }

    public func update(id: UUID, draft: TodoDraft) throws -> TodoItem {
        try context.performSync {
            let request = NSFetchRequest<NSManagedObject>(entityName: TodoCoreDataModel.entityName)
            request.fetchLimit = 1
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            guard let object = try context.fetch(request).first, var item = Self.map(object) else {
                throw NSError(domain: "TodoStorage", code: 404, userInfo: [NSLocalizedDescriptionKey: "Task not found"])
            }

            item.title = draft.title
            item.details = draft.details
            item.isCompleted = draft.isCompleted
            Self.fill(object, from: item)
            try context.save()
            return item
        }
    }

    public func delete(id: UUID) throws {
        try context.performSync {
            let request = NSFetchRequest<NSManagedObject>(entityName: TodoCoreDataModel.entityName)
            request.fetchLimit = 1
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            guard let object = try context.fetch(request).first else { return }
            context.delete(object)
            try context.save()
        }
    }

    public func search(query: String) throws -> [TodoItem] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return try fetchAll() }

        return try context.performSync {
            let request = NSFetchRequest<NSManagedObject>(entityName: TodoCoreDataModel.entityName)
            request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
            request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [
                NSPredicate(format: "title CONTAINS[cd] %@", normalized),
                NSPredicate(format: "details CONTAINS[cd] %@", normalized)
            ])
            return try context.fetch(request).compactMap(Self.map)
        }
    }

    public func hasAnyItems() throws -> Bool {
        try context.performSync {
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: TodoCoreDataModel.entityName)
            request.fetchLimit = 1
            return try context.count(for: request) > 0
        }
    }

    public func importSeed(_ items: [TodoItem]) throws {
        try context.performSync {
            for item in items {
                let object = NSEntityDescription.insertNewObject(forEntityName: TodoCoreDataModel.entityName, into: context)
                Self.fill(object, from: item)
            }
            try context.save()
        }
    }

    private static func map(_ object: NSManagedObject) -> TodoItem? {
        guard
            let id = object.value(forKey: "id") as? UUID,
            let title = object.value(forKey: "title") as? String,
            let details = object.value(forKey: "details") as? String,
            let createdAt = object.value(forKey: "createdAt") as? Date,
            let isCompleted = object.value(forKey: "isCompleted") as? Bool
        else { return nil }

        return TodoItem(id: id, title: title, details: details, createdAt: createdAt, isCompleted: isCompleted)
    }

    private static func fill(_ object: NSManagedObject, from item: TodoItem) {
        object.setValue(item.id, forKey: "id")
        object.setValue(item.title, forKey: "title")
        object.setValue(item.details, forKey: "details")
        object.setValue(item.createdAt, forKey: "createdAt")
        object.setValue(item.isCompleted, forKey: "isCompleted")
    }
}

private extension NSManagedObjectContext {
    func performSync<T>(_ block: () throws -> T) throws -> T {
        var result: Result<T, Error>!
        performAndWait {
            result = Result { try block() }
        }
        return try result.get()
    }
}
