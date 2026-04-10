@preconcurrency import Foundation

public final class DummyJSONAPI: TodoRemoteAPI, @unchecked Sendable {
    private struct Response: Decodable {
        let todos: [Item]
    }

    private struct Item: Decodable {
        let todo: String
        let completed: Bool
    }

    public init() {}

    public func loadTodos() async throws -> [TodoItem] {
        let url = URL(string: "https://dummyjson.com/todos")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(Response.self, from: data)
        return decoded.todos.map {
            TodoItem(title: $0.todo, details: "Imported from dummyjson.com", createdAt: .now, isCompleted: $0.completed)
        }
    }
}
