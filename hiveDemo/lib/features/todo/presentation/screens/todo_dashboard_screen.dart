import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_demo/core/theme/app_theme.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_event.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_state.dart';
import 'package:hive_demo/features/todo/presentation/widgets/todo_card.dart';
import 'package:hive_demo/features/todo/presentation/widgets/offline_status_banner.dart';
import 'package:hive_demo/features/todo/presentation/widgets/add_todo_dialog.dart';

class TodoDashboardScreen extends StatefulWidget {
  const TodoDashboardScreen({super.key});

  @override
  State<TodoDashboardScreen> createState() => _TodoDashboardScreenState();
}

class _TodoDashboardScreenState extends State<TodoDashboardScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: AppTheme.obsidianBg,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              _buildHeader(context),
              
              // Core state builder
              Expanded(
                child: BlocBuilder<TodoBloc, TodoState>(
                  builder: (context, state) {
                    if (state is TodoInitialState || state is TodoLoadingState) {
                      return _buildLoading();
                    } else if (state is TodoErrorState) {
                      return _buildError(context, state.message);
                    } else if (state is TodoLoadedState) {
                      return _buildContent(context, state);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const AddTodoDialog(),
          );
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        highlightElevation: 0,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.neonGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.neonTeal.withValues(alpha: 0.4),
                blurRadius: 12,
                spreadRadius: 2,
              )
            ],
          ),
          child: const Icon(
            Icons.add,
            color: Color(0xFF0D111A),
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TaskFlow Pro',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textPrimary,
                  letterSpacing: -1,
                ),
              ),
              Text(
                'Enterprise Offline Sync',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.neonTeal.withValues(alpha: 0.8),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          // Refresh Button
          IconButton(
            icon: const Icon(
              Icons.sync,
              color: AppTheme.neonTeal,
              size: 24,
            ),
            onPressed: () {
              context.read<TodoBloc>().add(const LoadTodosEvent(forceRefresh: true));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonTeal),
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Retrieving Tasks...',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppTheme.cyberPink,
              size: 56,
            ),
            const SizedBox(height: 16),
            const Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<TodoBloc>().add(const LoadTodosEvent(forceRefresh: true));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.cyberPink.withValues(alpha: 0.2),
                foregroundColor: AppTheme.cyberPink,
                side: const BorderSide(color: AppTheme.cyberPink, width: 1),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, TodoLoadedState state) {
    // Math for completion
    final total = state.allTodos.length;
    final completed = state.allTodos.where((t) => t.completed).length;
    final progress = total > 0 ? completed / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Completion Stats Panel
        _buildStatsPanel(completed, total, progress),
        
        // Search bar
        _buildSearchBar(context),
        
        // Filters Row
        _buildFiltersRow(context, state.currentFilter),
        
        // Unsynced Queue Banner
        OfflineStatusBanner(
          pendingCount: state.pendingSyncCount,
          isSyncing: state.isSyncing,
        ),
        
        // Todo List
        Expanded(
          child: state.filteredTodos.isEmpty
              ? _buildEmptyState(state.currentFilter, state.searchQuery)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: state.filteredTodos.length,
                  itemBuilder: (context, index) {
                    final todo = state.filteredTodos[index];
                    return TodoCard(key: ValueKey(todo.id), todo: todo);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatsPanel(int completed, int total, double progress) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x207C4DFF), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Workspace Progress',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    total == 0 ? 'No tasks logged' : '$completed of $total tasks completed',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              // Glowing percentage badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.royalIndigo.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.royalIndigo.withValues(alpha: 0.4), width: 1),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.neonTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Glow Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Container(color: const Color(0xFF0F1522)),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: MediaQuery.of(context).size.width * 0.8 * progress,
                    decoration: const BoxDecoration(
                      gradient: AppTheme.neonGradient,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: AppTheme.textPrimary),
        onChanged: (value) {
          context.read<TodoBloc>().add(SearchTodosEvent(value));
        },
        decoration: InputDecoration(
          hintText: 'Search tasks...',
          hintStyle: const TextStyle(color: AppTheme.textMuted),
          prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                  onPressed: () {
                    _searchController.clear();
                    context.read<TodoBloc>().add(const SearchTodosEvent(''));
                  },
                )
              : null,
          filled: true,
          fillColor: AppTheme.cardBg,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0x1000FFD1), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.neonTeal, width: 1.2),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFiltersRow(BuildContext context, String currentFilter) {
    final filters = ['All', 'Pending', 'Completed'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: filters.map((filter) {
          final isSelected = currentFilter == filter;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () {
                  context.read<TodoBloc>().add(FilterTodosEvent(filter));
                },
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: isSelected ? AppTheme.royalIndigo.withValues(alpha: 0.2) : AppTheme.cardBg,
                  foregroundColor: isSelected ? AppTheme.neonTeal : AppTheme.textSecondary,
                  side: BorderSide(
                    color: isSelected ? AppTheme.neonTeal.withValues(alpha: 0.4) : Colors.transparent,
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  filter,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(String currentFilter, String query) {
    IconData icon;
    String title;
    String sub;

    if (query.isNotEmpty) {
      icon = Icons.search_off_outlined;
      title = 'No results found';
      sub = 'Try searching for something else.';
    } else {
      switch (currentFilter) {
        case 'Pending':
          icon = Icons.playlist_add_check_outlined;
          title = 'No pending items!';
          sub = 'You have accomplished all your targets.';
          break;
        case 'Completed':
          icon = Icons.check_circle_outline;
          title = 'No completed items yet';
          sub = 'Work hard to crush your tasks!';
          break;
        default:
          icon = Icons.playlist_add_circle_outlined;
          title = 'Your workspace is empty';
          sub = 'Click the glowing plus button below to log your first task.';
      }
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: AppTheme.textMuted,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
