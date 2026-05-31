# 🚀 TaskFlow Pro - Enterprise Offline-First Todo Application

TaskFlow Pro is a state-of-the-art, production-grade Flutter application built using **Clean Architecture** principles and a robust, offline-first **Outbox Sync Engine**. 

The app features a custom glassmorphism visual style (Obsidian Theme), integrates **Hive** for ultra-fast local caching, delegates database transaction operations to background Isolates via Dart `compute` to eliminate main-thread jank, and coordinates dynamic synchronization with a mock REST server (`JSONPlaceholder`).

---

## 🏗️ Architecture & Core Design Pillars

The application follows absolute industry best practices to ensure strict decoupling, testability, and painless feature expansions:

1. **Domain Layer**: Complete isolation of the enterprise core business rules (Entities, Use Case contracts, and Repository interfaces). Completely pure from UI or data library imports.
2. **Data Layer**: Houses concrete implementations of database models, local Hive datasources, remote HTTP REST endpoints, and the outbox sync orchestrator.
3. **Presentation Layer**: Utilizes the highly reactive **BLoC** pattern (`flutter_bloc`) to cleanly manage states and map user inputs to backend actions.
4. **Centralized Generic Caching Wrapper**: Declares a generic database service contract (`HiveDatabaseService<T>`), completely decoupling data sources from direct package dependencies.
5. **Zero-Lock Background Isolates**: Utilizes Dart `compute` to offload intensive CRUD transactions to secondary OS threads, preventing frame drops while maintaining database consistency.

---

## 📂 Project Structure

```
lib/
├── core/
│   ├── errors/
│   │   ├── exceptions.dart            # Standard exceptions mapped to datasource failures
│   │   └── failures.dart              # Functional error objects used in UseCases (Either mapping)
│   ├── network/
│   │   └── network_info.dart          # Real-internet connectivity tracker (DNS lookup wrapper)
│   ├── services/
│   │   └── hive_database_service.dart # Centralized, generic database manager interface & impl
│   ├── theme/
│   │   └── app_theme.dart             # Modern Obsidian theme & glow shadows definitions
│   └── usecase/
│       └── usecase.dart               # Generic UseCase base class contract
├── features/
│   └── todo/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── todo_local_datasource.dart     # Handles Hive cache & sync queue storage
│       │   │   └── todo_remote_datasource.dart    # Manages raw HTTP requests to mock servers
│       │   ├── models/
│       │   │   ├── sync_action.dart               # Outbox action container (Hive TypeId: 1)
│       │   │   └── todo_model.dart                # JSON and Hive mapping model (Hive TypeId: 0)
│       │   └── repositories/
│       │       └── todo_repository_impl.dart      # Sync engine that handles optimistic updates
│       ├── domain/
│       │   ├── entities/
│       │   │   └── todo.dart                      # Core business model
│       │   ├── repositories/
│       │   │   └── todo_repository.dart           # Repository interface contract
│       │   └── usecases/
│       │       ├── add_todo.dart
│       │       ├── delete_todo.dart
│       │       ├── get_todos.dart
│       │       ├── sync_pending_todos.dart
│       │       └── update_todo.dart
│       └── presentation/
│           ├── bloc/
│           │   ├── todo_bloc.dart
│           │   ├── todo_event.dart
│           │   └── todo_state.dart
│           ├── screens/
│           │   └── todo_dashboard_screen.dart     # Glassmorphic task stats dashboard
│           └── widgets/
│               ├── add_todo_dialog.dart           # Elegant add-task modal with category chips
│               ├── category_badge.dart            # Vibrant indicator matching task group
│               ├── offline_status_banner.dart     # Outbox synchronizer widget with action buttons
│               └── todo_card.dart                 # Responsive todo card displaying status details
├── injection_container.dart                  # pre-registers GetIt instances & pre-opens boxes
└── main.dart                                 # Top-level main initialization file
```

---

## 🔄 How the Offline-First Sync Engine Works

The outbox architecture focuses on **Optimistic UI Updates**, ensuring that the UI reacts instantly to user actions, regardless of connectivity status:

1. **Local Writes**: When a mutation occurs (Create, Update, or Delete), the engine instantly updates the local cache, tags the item with `isPendingSync = true`, and reflects the change immediately on-screen.
2. **Online Execution**: If the internet is active, it calls the REST API. If successful, it clears the pending flags.
3. **Offline Outbox buffering**: If the network is down or the request fails, it records a `SyncAction` in the `sync_queue_box` outbox.
4. **Dynamic Queue Syncing (FIFO)**: When connectivity is restored, the queue reads transactions in order:
   - **Conflict Resolution**: If an item was added offline (`ADD`) and subsequently deleted (`DELETE`), the loop cancels both operations locally without redundant remote calls.
   - If an item was added offline (`ADD`) and then updated (`UPDATE`), the engine merges changes into a single clean `ADD` transaction.

---

## 🎨 obsidian Dark Design System

TaskFlow Pro presents a breathtaking, premium glassmorphism visual aesthetic:
* **Glassmorphic UI Elements**: Features transparent cards (`0x60161F30`) with neon teal borders and deep box-shadow glows.
* **Category Visual Badging**: Category badges adapt color and icons dynamically according to the category group (Work, Personal, Shopping, etc.).
* **Dynamic Outbox Status Bar**: Renders an amber status panel when the app is offline or contains pending changes, prompting the user with a micro-animated "Sync Now" CTA button.

---

## 🚀 Getting Started

Follow these steps to run TaskFlow Pro locally on your device or emulator:

### Prerequisites
Make sure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.

### 1. Retrieve Dependencies
Download and fetch all required packages:
```bash
flutter pub get
```

### 2. Run Code Generation
TaskFlow Pro uses `build_runner` to generate Hive database type adapters and JSON serializers:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Verify Code Health (Optional)
Ensure the workspace is in perfect static-analysis compliance:
```bash
flutter analyze
```

### 4. Run the Application
Launch the app in debug mode on your connected emulator or device:
```bash
flutter run
```

---

## ⚡ Technical Specifications

* **Flutter Version Compatibility**: Flutter 3.22+ and Flutter 3.27+ compliant.
* **State Management**: BLoC pattern using `flutter_bloc`.
* **Database / Local Cache**: Hive (fully integrated with Isolate-level background processing).
* **Dependency Injection**: GetIt (`get_it`).
* **Package Quality**: Zero warnings, zero deprecations (`withValues` and `CardThemeData`/`DialogThemeData` compliant), and fully null-safe.
