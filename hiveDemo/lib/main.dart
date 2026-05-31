import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive_demo/core/theme/app_theme.dart';
import 'package:hive_demo/features/todo/data/models/todo_model.dart';
import 'package:hive_demo/features/todo/data/models/sync_action.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_event.dart';
import 'package:hive_demo/features/todo/presentation/screens/todo_dashboard_screen.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive Type Adapters
  Hive.registerAdapter(TodoModelAdapter());
  Hive.registerAdapter(SyncActionAdapter());
  
  // Initialize dependency injection (includes pre-opening boxes)
  await di.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TodoBloc>(
      create: (_) => di.sl<TodoBloc>()..add(const LoadTodosEvent()),
      child: MaterialApp(
        title: 'TaskFlow Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const TodoDashboardScreen(),
      ),
    );
  }
}
