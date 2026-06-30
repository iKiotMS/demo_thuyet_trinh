import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../task_provider.dart';

class UnoptimizedTaskList extends ConsumerWidget {
  final String searchQuery;

  const UnoptimizedTaskList({required this.searchQuery, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskListProvider);

    // 2. INTENTIONAL BOTTLENECK: Heavy Operations in build().
    // We sort the tasks list by title every build frame, and simulate a heavy loop.
    final sortedTasks = tasks.toList()
      ..sort((a, b) {
        // Simulated slow sorting block (heavy work)
        int dummyCount = 0;
        for (int i = 0; i < 150000; i++) {
          dummyCount += i;
        }
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });

    // Filter tasks by search query
    final filteredTasks = sortedTasks.where((task) {
      return task.title.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    if (filteredTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.checklist, size: 64, color: Colors.white12),
            const SizedBox(height: 12),
            const Text(
              "No tasks found",
              style: TextStyle(color: Colors.white24),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredTasks.length,
      itemBuilder: (context, index) {
        final task = filteredTasks[index];

        // 3. INTENTIONAL BOTTLENECK: Inlined List Item rendering (No TaskTile widget)
        // 4. INTENTIONAL BOTTLENECK: UniqueKey() used to force full rebuild of states.
        // 6. INTENTIONAL BOTTLENECK: Large unoptimized images loaded directly via network.
        return Container(
          key: UniqueKey(),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: task.isDone
                  ? const Color(0xFF8B5CF6).withOpacity(0.2)
                  : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  task.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isDone
                            ? Colors.white38
                            : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        task.category,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  task.isDone
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: task.isDone
                      ? const Color(0xFF8B5CF6)
                      : Colors.white30,
                ),
                onPressed: () {
                  ref
                      .read(taskListProvider.notifier)
                      .toggleTask(task.id);
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
                onPressed: () {
                  ref
                      .read(taskListProvider.notifier)
                      .deleteTask(task.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
