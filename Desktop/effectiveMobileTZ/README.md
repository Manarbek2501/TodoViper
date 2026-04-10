# TodoVIPER (effectiveMobile TZ)

Реализация тестового задания ToDo с акцентом на архитектуру VIPER, фоновую обработку и хранение в CoreData.

## Что реализовано

- Сущность задачи (`TodoItem`): название, описание, дата создания, статус выполнения.
- CRUD-операции и поиск.
- Первичная загрузка задач из `https://dummyjson.com/todos` при первом запуске.
- Хранение данных в CoreData (`CoreDataTodoStorage`).
- Фоновая обработка операций через `DispatchQueue` (GCD) в `TodoListInteractor`.
- VIPER-слои:
  - `TodoListView`
  - `TodoListInteractorInput` / `TodoListInteractor`
  - `TodoListPresenter`
  - `TodoItem` / `TodoDraft` (Entity)
  - `TodoListRouterInput`
- Юнит-тесты на ключевую бизнес-логику.

## Структура

- `Sources/TodoVIPER/TodoVIPER.swift` — основной модуль (Entity + VIPER + Data layer).
- `Tests/TodoVIPERTests/TodoVIPERTests.swift` — тесты:
  - импорт при первом запуске,
  - создание/редактирование/удаление/поиск.

## Запуск тестов

```bash
swift test
```

## Интеграция в iOS UI

Пакет можно подключить в iOS-проект и использовать `TodoListPresenter` + `TodoListInteractor` как основу модуля списка задач.  
ViewController/SwiftUI-экран остается привязать к методам `didLoad`, `didCreate`, `didUpdate`, `didDelete`, `didSearch`.
