import 'package:equatable/equatable.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodosEvent extends TodoEvent {
  final bool forceRefresh;
  const LoadTodosEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class AddTodoEvent extends TodoEvent {
  final String title;
  final String category;

  const AddTodoEvent({required this.title, required this.category});

  @override
  List<Object?> get props => [title, category];
}

class ToggleTodoEvent extends TodoEvent {
  final Todo todo;
  const ToggleTodoEvent(this.todo);

  @override
  List<Object?> get props => [todo];
}

class DeleteTodoEvent extends TodoEvent {
  final String id;
  const DeleteTodoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class SyncQueueEvent extends TodoEvent {
  const SyncQueueEvent();
}

class FilterTodosEvent extends TodoEvent {
  final String filterType; // 'All', 'Pending', 'Completed'
  const FilterTodosEvent(this.filterType);

  @override
  List<Object?> get props => [filterType];
}

class SearchTodosEvent extends TodoEvent {
  final String query;
  const SearchTodosEvent(this.query);

  @override
  List<Object?> get props => [query];
}
