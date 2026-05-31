import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_demo/core/theme/app_theme.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_event.dart';
import 'package:hive_demo/features/todo/presentation/widgets/category_badge.dart';

class TodoCard extends StatelessWidget {
  final Todo todo;

  const TodoCard({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    final borderCol = todo.isPendingSync
        ? AppTheme.deepAmber.withValues(alpha: 0.4)
        : (todo.completed ? AppTheme.royalIndigo.withValues(alpha: 0.4) : AppTheme.cardBorderColor);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderCol, width: 1.2),
        boxShadow: todo.isPendingSync
            ? [
                BoxShadow(
                  color: AppTheme.deepAmber.withValues(alpha: 0.08),
                  blurRadius: 12,
                  spreadRadius: 2,
                )
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            context.read<TodoBloc>().add(ToggleTodoEvent(todo));
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Completed Checkbox
                GestureDetector(
                  onTap: () {
                    context.read<TodoBloc>().add(ToggleTodoEvent(todo));
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: todo.completed ? AppTheme.royalIndigo : AppTheme.textMuted,
                        width: 2,
                      ),
                      color: todo.completed ? AppTheme.royalIndigo.withValues(alpha: 0.2) : Colors.transparent,
                    ),
                    child: todo.completed
                        ? const Icon(
                            Icons.check,
                            size: 16,
                            color: AppTheme.neonTeal,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Title and details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: todo.completed ? AppTheme.textMuted : AppTheme.textPrimary,
                          decoration: todo.completed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CategoryBadge(category: todo.category),
                          const SizedBox(width: 8),
                          
                          // Sync Status indicator
                          if (todo.isPendingSync)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.deepAmber.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.deepAmber.withValues(alpha: 0.3), width: 0.8),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 8,
                                    height: 8,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      valueColor: AlwaysStoppedAnimation(AppTheme.deepAmber),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Pending Sync: ${todo.pendingAction}',
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.deepAmber,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00E676).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.cloud_done_outlined,
                                    size: 10,
                                    color: Color(0xFF00E676),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Synced',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00E676),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Delete button
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppTheme.cyberPink,
                    size: 20,
                  ),
                  onPressed: () {
                    // Quick confirm animation/dialog can be handled, but direct event is fast and responsive!
                    context.read<TodoBloc>().add(DeleteTodoEvent(todo.id));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
