import 'package:equatable/equatable.dart';

class Todo extends Equatable {
  final String id;
  final String title;
  final bool completed;
  final String category;
  final bool isPendingSync;
  final String? pendingAction; // 'ADD', 'UPDATE', 'DELETE'

  const Todo({
    required this.id,
    required this.title,
    this.completed = false,
    this.category = 'Personal',
    this.isPendingSync = false,
    this.pendingAction,
  });

  Todo copyWith({
    String? id,
    String? title,
    bool? completed,
    String? category,
    bool? isPendingSync,
    String? pendingAction,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      category: category ?? this.category,
      isPendingSync: isPendingSync ?? this.isPendingSync,
      pendingAction: pendingAction ?? this.pendingAction,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        completed,
        category,
        isPendingSync,
        pendingAction,
      ];
}
