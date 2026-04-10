import Foundation

public protocol TodoStorage: Sendable {
    func fetchAll() throws -> [TodoItem]
    func create(_ draft: TodoDraft) throws -> TodoItem
    func update(id: UUID, draft: TodoDraft) throws -> TodoItem
    func delete(id: UUID) throws
    func search(query: String) throws -> [TodoItem]
    func hasAnyItems() throws -> Bool
    func importSeed(_ items: [TodoItem]) throws
}

public protocol TodoRemoteAPI: Sendable {
    func loadTodos() async throws -> [TodoItem]
}

public protocol TodoListView: AnyObject {
    func render(_ items: [TodoItem])
    func renderError(_ message: String)
}

public protocol TodoListInteractorInput: AnyObject {
    func bootstrap(completion: @escaping (Result<[TodoItem], Error>) -> Void)
    func fetchAll(completion: @escaping (Result<[TodoItem], Error>) -> Void)
    func add(draft: TodoDraft, completion: @escaping (Result<[TodoItem], Error>) -> Void)
    func edit(id: UUID, draft: TodoDraft, completion: @escaping (Result<[TodoItem], Error>) -> Void)
    func remove(id: UUID, completion: @escaping (Result<[TodoItem], Error>) -> Void)
    func search(query: String, completion: @escaping (Result<[TodoItem], Error>) -> Void)
}

public protocol TodoListRouterInput: AnyObject {
    func openEditor(for item: TodoItem?)
}
