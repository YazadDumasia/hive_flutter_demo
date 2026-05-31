import 'package:equatable/equatable.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';

abstract class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object?> get props => [];
}

class TodoInitialState extends TodoState {}

class TodoLoadingState extends TodoState {}

class TodoLoadedState extends TodoState {
  final List<Todo> allTodos;
  final List<Todo> filteredTodos;
  final bool isSyncing;
  final int pendingSyncCount;
  final String currentFilter; // 'All', 'Pending', 'Completed'
  final String searchQuery;
  final String? syncMessage;

  const TodoLoadedState({
    required this.allTodos,
    required this.filteredTodos,
    this.isSyncing = false,
    this.pendingSyncCount = 0,
    this.currentFilter = 'All',
    this.searchQuery = '',
    this.syncMessage,
  });

  TodoLoadedState copyWith({
    List<Todo>? allTodos,
    List<Todo>? filteredTodos,
    bool? isSyncing,
    int? pendingSyncCount,
    String? currentFilter,
    String? searchQuery,
    String? syncMessage,
  }) {
    return TodoLoadedState(
      allTodos: allTodos ?? this.allTodos,
      filteredTodos: filteredTodos ?? this.filteredTodos,
      isSyncing: isSyncing ?? this.isSyncing,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      currentFilter: currentFilter ?? this.currentFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      syncMessage: syncMessage ?? this.syncMessage,
    );
  }

  @override
  List<Object?> get props => [
        allTodos,
        filteredTodos,
        isSyncing,
        pendingSyncCount,
        currentFilter,
        searchQuery,
        syncMessage,
      ];
}

class TodoErrorState extends TodoState {
  final String message;
  const TodoErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
