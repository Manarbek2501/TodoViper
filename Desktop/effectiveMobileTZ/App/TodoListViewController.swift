import UIKit

final class TodoListViewController: UIViewController, TodoListView {
    private var items: [TodoItem] = []
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let searchController = UISearchController(searchResultsController: nil)

    private lazy var interactor: TodoListInteractorInput = {
        TodoListInteractor(storage: CoreDataTodoStorage(), remote: DummyJSONAPI())
    }()
    private lazy var router: TodoListRouter = {
        TodoListRouter(viewController: self)
    }()
    private lazy var presenter: TodoListPresenter = {
        TodoListPresenter(view: self, interactor: interactor, router: router)
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "ToDo List"
        view.backgroundColor = .systemBackground
        setupTable()
        setupSearch()
        setupActions()
        presenter.didLoad()
    }

    func render(_ items: [TodoItem]) {
        self.items = items
        tableView.reloadData()
    }

    func renderError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func setupTable() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupSearch() {
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchResultsUpdater = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setupActions() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )
        router.onSave = { [weak self] item, draft in
            guard let self else { return }
            if let item {
                self.presenter.didUpdate(id: item.id, draft: draft)
            } else {
                self.presenter.didCreate(draft: draft)
            }
        }
    }

    @objc private func addTapped() {
        presenter.didTapAdd()
    }
}

extension TodoListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = items[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var content = UIListContentConfiguration.subtitleCell()
        content.text = item.title
        content.secondaryText = item.details
        cell.contentConfiguration = content
        cell.accessoryType = item.isCompleted ? .checkmark : .none
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter.didTapEdit(items[indexPath.row])
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self else { return done(false) }
            self.presenter.didDelete(id: self.items[indexPath.row].id)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

extension TodoListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        presenter.didSearch(searchController.searchBar.text ?? "")
    }
}
