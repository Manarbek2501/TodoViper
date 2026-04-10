@preconcurrency import Foundation

public final class TodoListInteractor: TodoListInteractorInput, @unchecked Sendable {
    private let storage: TodoStorage
    private let remote: TodoRemoteAPI
    private let firstLaunchKey: String
    private let defaults: UserDefaults
    private let workerQueue = DispatchQueue(label: "todo.worker.queue", qos: .userInitiated, attributes: .concurrent)

    public init(
        storage: TodoStorage,
        remote: TodoRemoteAPI,
        defaults: UserDefaults = .standard,
        firstLaunchKey: String = "todo.first.launch.seeded"
    ) {
        self.storage = storage
        self.remote = remote
        self.defaults = defaults
        self.firstLaunchKey = firstLaunchKey
    }

    public func bootstrap(completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        workerQueue.async { [storage, remote, defaults, firstLaunchKey] in
            do {
                let seeded = defaults.bool(forKey: firstLaunchKey)
                let hasItems = try storage.hasAnyItems()
                if !seeded && !hasItems {
                    let items = try Self.await { try await remote.loadTodos() }
                    try storage.importSeed(items)
                    defaults.set(true, forKey: firstLaunchKey)
                }
                completion(.success(try storage.fetchAll()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    public func fetchAll(completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        workerQueue.async { [storage] in
            do { completion(.success(try storage.fetchAll())) }
            catch { completion(.failure(error)) }
        }
    }

    public func add(draft: TodoDraft, completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        workerQueue.async { [storage] in
            do {
                _ = try storage.create(draft)
                completion(.success(try storage.fetchAll()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    public func edit(id: UUID, draft: TodoDraft, completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        workerQueue.async { [storage] in
            do {
                _ = try storage.update(id: id, draft: draft)
                completion(.success(try storage.fetchAll()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    public func remove(id: UUID, completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        workerQueue.async { [storage] in
            do {
                try storage.delete(id: id)
                completion(.success(try storage.fetchAll()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    public func search(query: String, completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        workerQueue.async { [storage] in
            do { completion(.success(try storage.search(query: query))) }
            catch { completion(.failure(error)) }
        }
    }

    private static func await<T>(_ closure: @escaping @Sendable () async throws -> T) throws -> T {
        let semaphore = DispatchSemaphore(value: 0)
        var result: Result<T, Error>!

        Task {
            do {
                result = .success(try await closure())
            } catch {
                result = .failure(error)
            }
            semaphore.signal()
        }

        semaphore.wait()
        return try result.get()
    }
}
