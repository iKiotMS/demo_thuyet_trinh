import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'task_model.dart';

part 'task_provider.g.dart';

@riverpod
class TaskList extends _$TaskList {
  @override
  List<Task> build() {
    return [
      Task(
        id: '1',
        title: 'Design UI for Taskly App',
        isDone: true,
        imageUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800&auto=format&fit=crop&q=60',
        category: 'Design',
      ),
      Task(
        id: '2',
        title: 'Draft presentation slides',
        isDone: false,
        imageUrl: 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=800&auto=format&fit=crop&q=60',
        category: 'Work',
      ),
      Task(
        id: '3',
        title: 'Refactor main view layout code',
        isDone: false,
        imageUrl: 'https://images.unsplash.com/photo-1542831371-29b0f74f9713?w=800&auto=format&fit=crop&q=60',
        category: 'Development',
      ),
      Task(
        id: '4',
        title: 'Cardio workout - Gym session',
        isDone: false,
        imageUrl: 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=800&auto=format&fit=crop&q=60',
        category: 'Fitness',
      ),
    ];
  }

  void addTask(String title, String category, String imageUrl) {
    state = [
      ...state,
      Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        imageUrl: imageUrl.isEmpty
            ? 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=800&auto=format&fit=crop&q=60'
            : imageUrl,
        category: category,
      ),
    ];
  }

  void toggleTask(String id) {
    state = [
      for (final task in state)
        if (task.id == id) task.copyWith(isDone: !task.isDone) else task,
    ];
  }

  void deleteTask(String id) {
    state = state.where((task) => task.id != id).toList();
  }
}
