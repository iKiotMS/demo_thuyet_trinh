# Taskly Optimization Guide (Aligned with Slides)

This guide shows you step-by-step how to resolve the performance bottlenecks in this project, matching the **4 Optimization Techniques** and **Demo 12.2** from your presentation slides.

---

## 🚀 Optimization Technique 1: Use const Effectively (Slide 8)

### 🔴 The Issue (Unoptimized)
* **Target Files**: 
  * [main.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/main.dart)
  * [app_header.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/app_header.dart)
  * [task_input_field.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/task_input_field.dart)
* **Code Example**:
  ```dart
  // Inside task_input_field.dart:
  Text(
    "Create New Task",
    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  )
  ```
* **Why it's bad**: Static, unchanging widgets are re-instantiated and recreated in memory on every frame update, wasting CPU and RAM.

### 🟢 How to Fix (Optimized)
Prepend the `const` keyword to all static widgets. This tells Flutter to cache them at compile-time and skip them during layout rebuilds:
```dart
const Text(
  "Create New Task",
  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
)
```

---

## 🚀 Optimization Technique 2: Extract Widgets & Fine-grained Listening (Slides 9 & 13–15)

### 🔴 The Issue (Unoptimized)
* **Target Files**:
  * [main.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/main.dart) (Root Watcher)
  * [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart) (Inline Rendering)
* **Code**:
  ```dart
  // In main.dart:
  final tasks = ref.watch(taskListProvider); // watches entire list at the top level
  ```
  ```dart
  // In unoptimized_task_list.dart:
  itemBuilder: (context, index) {
    return Container( ... /* inline layout card */ ... );
  }
  ```
* **Why it's bad**: 
  1. Root watcher: Any change in task list state (like typing, toggling, or adding) causes the entire `TaskListScreen` (including static text fields) to rebuild.
  2. Inline layout: Flutter must reconstruct all list card widgets whenever *any* checklist item changes.

### 🟢 How to Fix (Optimized)
1. **Stop Root Watching**: Remove `ref.watch(taskListProvider)` from [main.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/main.dart). Update [app_header.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/app_header.dart) to watch completion stats internally using a selective watcher:
   ```dart
   final tasksCount = ref.watch(taskListProvider.select((list) => list.length));
   ```
2. **Extract Widget**: Move the task card container into its own file [task_tile.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/task_tile.dart):
   ```dart
   class TaskTile extends ConsumerWidget {
     final String taskId;
     const TaskTile({required this.taskId, super.key});

     @override
     Widget build(BuildContext context, WidgetRef ref) {
       // Watch ONLY this specific task card item
       final task = ref.watch(taskListProvider.select(
         (list) => list.firstWhere((t) => t.id == taskId),
       ));
       return Container( ... /* card UI details */ ... );
     }
   }
   ```
3. Use the extracted widget inside [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart):
   ```dart
   itemBuilder: (context, index) => TaskTile(taskId: filteredTasks[index].id)
   ```

---

## 🚀 Optimization Technique 3: Avoid Heavy Work in build() (Slide 10)

### 🔴 The Issue (Unoptimized)
* **Target File**: [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart)
* **Code**:
  ```dart
  // Inside build():
  final sortedTasks = tasks.toList()
    ..sort((a, b) {
      int dummyCount = 0;
      for (int i = 0; i < 150000; i++) {
        dummyCount += i; // Simulated heavy work
      }
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
  ```
* **Why it's bad**: Running heavy CPU calculations (sorting list items, loop loops) inside `build()` blocks the main UI rendering thread, causing visible scrolling lag (dropped frames).

### 🟢 How to Fix (Optimized)
Perform and cache the sorted list inside a dedicated provider.

1. Add a provider to [task_provider.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/task_provider.dart):
   ```dart
   @riverpod
   List<Task> sortedTasks(SortedTasksRef ref) {
     final tasks = ref.watch(taskListProvider);
     return tasks.toList()..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
   }
   ```
2. Re-run Riverpod generator: `dart run build_runner build`.
3. In [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart), watch the cached sorted list instead of sorting inline:
   ```dart
   final sortedTasks = ref.watch(sortedTasksProvider);
   ```

---

## 🚀 Optimization Technique 4: Using Keys Properly (Slide 11)

### 🔴 The Issue (Unoptimized)
* **Target File**: [unoptimized_task_list.dart](file:///mnt/01DC7C8DA7C9DE90/Study%20documents/University%20Works/Semester%208/PRM393%20Mobile%20Programming/Code/demo_thuyet_trinh/lib/widgets/unoptimized_task_list.dart)
* **Code**:
  ```dart
  return Container(
    key: UniqueKey(), // BAD: Generates a brand new key every render build
    ...
  );
  ```
* **Why it's bad**: Flutter assumes the widget is entirely new because the key changed. This destroys its state, causes scroll/focus issues, and forces images to re-decode.

### 🟢 How to Fix (Optimized)
Provide a stable key linked directly to the task's unique ID:
```dart
return TaskTile(
  key: ValueKey(task.id), // GOOD: Preserves existing widget state
  taskId: task.id,
);
```

---

## 🚀 Demo 12.2: Image Optimization (Slide 16)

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
* **Why it's bad**: The main thread decodes a massive 3000px high-resolution raw image file from network buffers down to a 60px display layout on the fly, stalling scrolls.

### 🟢 How to Fix (Optimized)
Constrain decode size, use caching, and display a fast assets placeholder:
```dart
FadeInImage.assetNetwork(
  placeholder: 'assets/loading.png',
  image: task.imageUrl,
  width: 60,
  height: 60,
  fit: BoxFit.cover,
  imageCacheWidth: 120, // Decodes image only up to 120px (saves GPU RAM)
  imageCacheHeight: 120,
)
```
*Tip: Call `precacheImage(AssetImage('assets/loading.png'), context);` in `initState()` to cache the placeholder before it displays.*
