# Taskly Optimization Guide (Modular Riverpod Generator Edition)

This guide documents the **6 intentional performance bottlenecks** split across modular widget files in this project and provides step-by-step instructions on how to optimize them during your live presentation.

---

## 🚀 1. Root-Level Widget Watching (Screen Rebuilds)

### 🔴 The Issue (Unoptimized)
* **Target File**: [main.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/main.dart)
* **Code**:
  ```dart
  // Inside TaskListScreen build():
  final tasks = ref.watch(taskListProvider);
  ```
* **Why it's bad**: Watching the full state list at the root causes the entire parent scaffold (including the title, inputs, search box) to completely rebuild whenever any single task is added, deleted, or toggled.

### 🟢 How to Fix (Optimized)
1. Remove `final tasks = ref.watch(taskListProvider);` from [main.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/main.dart).
2. Inside `AppHeader`, instead of passing `tasks` down as a parameter, make `AppHeader` watch the length or the tasks list directly, or pass only the counts.
3. Keep [main.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/main.dart) static (which means its `build` method will build only once!).

---

## 🚀 2. Heavy Sorting inside build()

### 🔴 The Issue (Unoptimized)
* **Target File**: [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart)
* **Code**:
  ```dart
  // Inside build():
  final sortedTasks = tasks.toList()
    ..sort((a, b) {
      int dummyCount = 0;
      for (int i = 0; i < 150000; i++) {
        dummyCount += i; // Simulated lag
      }
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
  ```
* **Why it's bad**: Re-sorting lists and executing CPU-heavy loops on every single frame refresh locks the UI thread and drops frames during scrolls.

### 🟢 How to Fix (Optimized)
Create a memoized provider for sorting. It will run only when tasks are added or deleted.

1. Add a provider in [task_provider.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/task_provider.dart):
   ```dart
   @riverpod
   List<Task> sortedTasks(SortedTasksRef ref) {
     final tasks = ref.watch(taskListProvider);
     return tasks.toList()..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
   }
   ```
2. Re-run generation: `dart run build_runner build`.
3. In [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart), watch the new provider instead of sorting inline:
   ```dart
   final sortedTasks = ref.watch(sortedTasksProvider);
   ```

---

## 🚀 3. Inline List Item Rendering (No Widget Extraction)

### 🔴 The Issue (Unoptimized)
* **Target File**: [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart)
* **Code**:
  ```dart
  itemBuilder: (context, index) {
    final task = filteredTasks[index];
    return Container( ... /* raw card layout containing 40+ lines of widgets */ ... );
  }
  ```
* **Why it's bad**: When one task card undergoes changes (like toggling checkbox), Flutter is forced to rebuild the widget layouts of *all* visible task elements on screen.

### 🟢 How to Fix (Optimized)
Extract the card item layout from [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart) into a standalone class widget `TaskTile` extending `ConsumerWidget`.

1. Create a `TaskTile` widget in [task_tile.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/task_tile.dart):
   ```dart
   class TaskTile extends ConsumerWidget {
     final String taskId;
     const TaskTile({required this.taskId, super.key});

     @override
     Widget build(BuildContext context, WidgetRef ref) {
       final task = ref.watch(taskListProvider.select(
         (list) => list.firstWhere((t) => t.id == taskId),
       ));

       return Container(
         // Insert modular task card layout here...
       );
     }
   }
   ```
2. Replace inline builder with `TaskTile(taskId: task.id)` inside `ListView.builder`.

---

## 🚀 4. Rebuilds with `UniqueKey()`

### 🔴 The Issue (Unoptimized)
* **Target File**: [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart)
* **Code**:
  ```dart
  return Container(
    key: UniqueKey(), // BAD: Destroys layout cache on every frame refresh
    ...
  );
  ```
* **Why it's bad**: UniqueKey triggers complete recreation of layout nodes. This causes text focus errors, cancels layout animations, and forces images to reload.

### 🟢 How to Fix (Optimized)
Change the key to a stable identifier linked directly to the task ID:
```dart
return TaskTile(
  key: ValueKey(task.id), // GOOD: Preserves existing widget state
  taskId: task.id,
);
```

---

## 🚀 5. Missing `const` Constructors

### 🔴 The Issue (Unoptimized)
* **Target Files**: [main.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/main.dart), [app_header.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/app_header.dart), [task_input_field.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/task_input_field.dart)
* **Code**:
  ```dart
  Text("Create New Task", style: TextStyle(...)) // Static texts
  SizedBox(height: 20)
  ```
* **Why it's bad**: Static layout blocks are fully re-allocated in memory on every render loop.

### 🟢 How to Fix (Optimized)
Add compile-time `const` constructors:
```dart
const Text("Create New Task", style: TextStyle(...))
const SizedBox(height: 20)
```

---

## 🚀 6. Unoptimized Raw Images

### 🔴 The Issue (Unoptimized)
* **Target File**: [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart)
* **Code**:
  ```dart
  Image.network(
    task.imageUrl,
    width: 60,
    height: 60,
    fit: BoxFit.cover,
  )
  ```
* **Why it's bad**: Re-fetches and decodes large 3000px high-resolution images from network buffers directly on the main UI rendering thread.

### 🟢 How to Fix (Optimized)
Constrain the image decode size and use `FadeInImage` with pre-caching:
```dart
FadeInImage.assetNetwork(
  placeholder: 'assets/loading.png',
  image: task.imageUrl,
  width: 60,
  height: 60,
  fit: BoxFit.cover,
  imageCacheWidth: 120, // Decodes image only up to 120px wide (huge RAM savings)
  imageCacheHeight: 120,
)
```
