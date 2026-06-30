import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'task_provider.dart';
import 'widgets/app_header.dart';
import 'widgets/task_input_field.dart';
import 'widgets/unoptimized_task_list.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taskly Premium',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F15),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
      ),
      home: TaskListScreen(),
    );
  }
}

class TaskListScreen extends ConsumerStatefulWidget {
  TaskListScreen({super.key}); // INTENTIONAL BOTTLENECK: Missing const on constructor

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    // 1. INTENTIONAL BOTTLENECK: Root level watcher.
    // Watches the entire list notifier state.
    // Any single action (add/toggle/delete) rebuilds the entire TaskListScreen view.
    final tasks = ref.watch(taskListProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F0F15),
              Color(0xFF161622),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Modular Header stats widget
                AppHeader(tasks: tasks),
                const SizedBox(height: 20),

                // Search Box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: InputDecoration(
                      icon: Icon(Icons.search, color: Colors.white.withOpacity(0.5)),
                      border: InputBorder.none,
                      hintText: "Search tasks...",
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Modular Input form field
                // INTENTIONAL BOTTLENECK: Missing const on widget
                TaskInputField(),
                const SizedBox(height: 20),

                // Task List Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Tasks List",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    Text(
                      "${tasks.length} items",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 12),

                // Modular Unoptimized list view containing the list sorting, UniqueKey, inline tiles, and raw images.
                Expanded(
                  child: UnoptimizedTaskList(searchQuery: _searchQuery),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
