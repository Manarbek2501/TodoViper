import Foundation
import Dispatch
import Testing
@testable import TodoVIPER

private final class MockRemoteAPI: TodoRemoteAPI, @unchecked Sendable {
    let items: [TodoItem]
    init(items: [TodoItem]) { self.items = items }
    func loadTodos() async throws -> [TodoItem] { items }
}

private extension TodoListInteractor {
    func wait(_ block: (@escaping (Result<[TodoItem], Error>) -> Void) -> Void) throws -> [TodoItem] {
        let semaphore = DispatchSemaphore(value: 0)
        var result: Result<[TodoItem], Error>!
        block {
            result = $0
            semaphore.signal()
        }
        semaphore.wait()
        return try result.get()
    }
}

@Test func importsOnFirstLaunch() throws {
    let storage = CoreDataTodoStorage(inMemory: true)
    let defaults = UserDefaults(suiteName: #function)!
    defaults.removePersistentDomain(forName: #function)
    let remoteItems = [TodoItem(title: "Seed", details: "from api", isCompleted: false)]
    let interactor = TodoListInteractor(
        storage: storage,
        remote: MockRemoteAPI(items: remoteItems),
        defaults: defaults,
        firstLaunchKey: "seeded"
    )

    let fetched = try interactor.wait(interactor.bootstrap)
    #expect(fetched.count == 1)
    #expect(fetched.first?.title == "Seed")
    #expect(defaults.bool(forKey: "seeded") == true)
}

@Test func createEditDeleteAndSearch() throws {
    let storage = CoreDataTodoStorage(inMemory: true)
    let defaults = UserDefaults(suiteName: #function)!
    defaults.removePersistentDomain(forName: #function)
    let interactor = TodoListInteractor(
        storage: storage,
        remote: MockRemoteAPI(items: []),
        defaults: defaults,
        firstLaunchKey: "seeded"
    )

    let afterCreate = try interactor.wait { done in
        interactor.add(draft: TodoDraft(title: "Buy milk", details: "2L"), completion: done)
    }
    #expect(afterCreate.count == 1)
    let created = try #require(afterCreate.first)

    let afterEdit = try interactor.wait { done in
        interactor.edit(
            id: created.id,
            draft: TodoDraft(title: "Buy milk and bread", details: "2L and 1 loaf", isCompleted: true),
            completion: done
        )
    }
    #expect(afterEdit.first?.isCompleted == true)

    let search = try interactor.wait { done in
        interactor.search(query: "bread", completion: done)
    }
    #expect(search.count == 1)

    let afterDelete = try interactor.wait { done in
        interactor.remove(id: created.id, completion: done)
    }
    #expect(afterDelete.isEmpty)
}
