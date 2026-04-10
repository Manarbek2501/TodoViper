import UIKit

final class TodoListRouter: TodoListRouterInput {
    weak var viewController: UIViewController?
    var onSave: ((TodoItem?, TodoDraft) -> Void)?

    init(viewController: UIViewController?) {
        self.viewController = viewController
    }

    func openEditor(for item: TodoItem?) {
        let alert = UIAlertController(
            title: item == nil ? "New Task" : "Edit Task",
            message: nil,
            preferredStyle: .alert
        )
        alert.addTextField { tf in
            tf.placeholder = "Title"
            tf.text = item?.title
        }
        alert.addTextField { tf in
            tf.placeholder = "Description"
            tf.text = item?.details
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            guard
                let title = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                let details = alert?.textFields?.dropFirst().first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                !title.isEmpty
            else { return }

            let draft = TodoDraft(title: title, details: details, isCompleted: item?.isCompleted ?? false)
            self?.onSave?(item, draft)
        })

        viewController?.present(alert, animated: true)
    }
}
