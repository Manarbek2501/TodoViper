import Foundation

public final class TodoListPresenter {
    private weak var view: TodoListView?
    private let interactor: TodoListInteractorInput
    private let router: TodoListRouterInput

    public init(view: TodoListView, interactor: TodoListInteractorInput, router: TodoListRouterInput) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }

    public func didLoad() {
        interactor.bootstrap { [weak self] result in
            self?.handle(result)
        }
    }

    public func didTapAdd() {
        router.openEditor(for: nil)
    }

    public func didTapEdit(_ item: TodoItem) {
        router.openEditor(for: item)
    }

    public func didCreate(draft: TodoDraft) {
        interactor.add(draft: draft) { [weak self] result in
            self?.handle(result)
        }
    }

    public func didUpdate(id: UUID, draft: TodoDraft) {
        interactor.edit(id: id, draft: draft) { [weak self] result in
            self?.handle(result)
        }
    }

    public func didDelete(id: UUID) {
        interactor.remove(id: id) { [weak self] result in
            self?.handle(result)
        }
    }

    public func didSearch(_ query: String) {
        interactor.search(query: query) { [weak self] result in
            self?.handle(result)
        }
    }

    private func handle(_ result: Result<[TodoItem], Error>) {
        switch result {
        case .success(let items):
            DispatchQueue.main.async { [weak self] in self?.view?.render(items) }
        case .failure(let error):
            DispatchQueue.main.async { [weak self] in self?.view?.renderError(error.localizedDescription) }
        }
    }
}
