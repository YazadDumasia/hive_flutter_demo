import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:hive_demo/core/usecase/usecase.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';
import 'package:hive_demo/features/todo/domain/usecases/get_todos.dart';
import 'package:hive_demo/features/todo/domain/usecases/add_todo.dart';
import 'package:hive_demo/features/todo/domain/usecases/update_todo.dart';
import 'package:hive_demo/features/todo/domain/usecases/delete_todo.dart';
import 'package:hive_demo/features/todo/domain/usecases/sync_pending_todos.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_event.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodosUseCase getTodosUseCase;
  final AddTodoUseCase addTodoUseCase;
  final UpdateTodoUseCase updateTodoUseCase;
  final DeleteTodoUseCase deleteTodoUseCase;
  final SyncPendingTodosUseCase syncPendingTodosUseCase;

  static const _uuid = Uuid();

  TodoBloc({
    required this.getTodosUseCase,
    required this.addTodoUseCase,
    required this.updateTodoUseCase,
    required this.deleteTodoUseCase,
    required this.syncPendingTodosUseCase,
  }) : super(TodoInitialState()) {
    on<LoadTodosEvent>(_onLoadTodos);
    on<AddTodoEvent>(_onAddTodo);
    on<ToggleTodoEvent>(_onToggleTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<SyncQueueEvent>(_onSyncQueue);
    on<FilterTodosEvent>(_onFilterTodos);
    on<SearchTodosEvent>(_onSearchTodos);
  }

  Future<void> _onLoadTodos(LoadTodosEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    
    // Only show full screen loading on first fetch
    if (currentState is! TodoLoadedState) {
      emit(TodoLoadingState());
    }

    final result = await getTodosUseCase(GetTodosParams(forceRefresh: event.forceRefresh));

    result.fold(
      (failure) => emit(TodoErrorState(failure.message)),
      (todos) {
        final pendingCount = todos.where((t) => t.isPendingSync).length;
        
        String filter = 'All';
        String search = '';
        if (currentState is TodoLoadedState) {
          filter = currentState.currentFilter;
          search = currentState.searchQuery;
        }

        final filtered = _applyFilterAndSearch(todos, filter, search);
        
        emit(TodoLoadedState(
          allTodos: todos,
          filteredTodos: filtered,
          pendingSyncCount: pendingCount,
          currentFilter: filter,
          searchQuery: search,
        ));
      },
    );
  }

  Future<void> _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoadedState) {
      final newTodo = Todo(
        id: _uuid.v4(),
        title: event.title,
        category: event.category,
        completed: false,
      );

      final result = await addTodoUseCase(newTodo);

      result.fold(
        (failure) => emit(TodoErrorState(failure.message)),
        (_) {
          // Immediately reload to pull the new cached item into the UI list
          add(const LoadTodosEvent());
        },
      );
    }
  }

  Future<void> _onToggleTodo(ToggleTodoEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoadedState) {
      final updatedTodo = event.todo.copyWith(completed: !event.todo.completed);
      
      final result = await updateTodoUseCase(updatedTodo);

      result.fold(
        (failure) => emit(TodoErrorState(failure.message)),
        (_) {
          add(const LoadTodosEvent());
        },
      );
    }
  }

  Future<void> _onDeleteTodo(DeleteTodoEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoadedState) {
      final result = await deleteTodoUseCase(event.id);

      result.fold(
        (failure) => emit(TodoErrorState(failure.message)),
        (_) {
          add(const LoadTodosEvent());
        },
      );
    }
  }

  Future<void> _onSyncQueue(SyncQueueEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoadedState) {
      emit(currentState.copyWith(isSyncing: true, syncMessage: 'Synchronizing actions...'));

      final result = await syncPendingTodosUseCase(const NoParams());

      result.fold(
        (failure) {
          add(const LoadTodosEvent());
          // Wait, to show the error message, we let LoadTodos complete then emit the message
          // but BLoC handles sequential events, so we can dispatch LoadTodos and state will restore
        },
        (_) {
          add(const LoadTodosEvent());
        },
      );
    }
  }

  void _onFilterTodos(FilterTodosEvent event, Emitter<TodoState> emit) {
    final currentState = state;
    if (currentState is TodoLoadedState) {
      final filtered = _applyFilterAndSearch(
        currentState.allTodos,
        event.filterType,
        currentState.searchQuery,
      );

      emit(currentState.copyWith(
        currentFilter: event.filterType,
        filteredTodos: filtered,
      ));
    }
  }

  void _onSearchTodos(SearchTodosEvent event, Emitter<TodoState> emit) {
    final currentState = state;
    if (currentState is TodoLoadedState) {
      final filtered = _applyFilterAndSearch(
        currentState.allTodos,
        currentState.currentFilter,
        event.query,
      );

      emit(currentState.copyWith(
        searchQuery: event.query,
        filteredTodos: filtered,
      ));
    }
  }

  // Pure function helper to filter and search todos
  List<Todo> _applyFilterAndSearch(List<Todo> todos, String filter, String query) {
    List<Todo> filtered = todos;

    // Apply Filter
    if (filter == 'Pending') {
      filtered = todos.where((t) => !t.completed).toList();
    } else if (filter == 'Completed') {
      filtered = todos.where((t) => t.completed).toList();
    }

    // Apply Search Query
    if (query.trim().isNotEmpty) {
      final lowercaseQuery = query.toLowerCase();
      filtered = filtered
          .where((t) => t.title.toLowerCase().contains(lowercaseQuery))
          .toList();
    }

    // Sort: items pending sync always bubble up to show prominent feedback!
    // Followed by normal completion ordering
    filtered.sort((a, b) {
      if (a.isPendingSync && !b.isPendingSync) return -1;
      if (!a.isPendingSync && b.isPendingSync) return 1;
      return a.completed == b.completed ? 0 : (a.completed ? 1 : -1);
    });

    return filtered;
  }
}
