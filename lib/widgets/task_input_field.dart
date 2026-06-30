import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../task_provider.dart';

class TaskInputField extends ConsumerStatefulWidget {
  const TaskInputField({super.key});

  @override
  ConsumerState<TaskInputField> createState() => _TaskInputFieldState();
}

class _TaskInputFieldState extends ConsumerState<TaskInputField> {
  final TextEditingController _taskController = TextEditingController();
  String _selectedCategory = 'Work';
  final List<String> _categories = ['Work', 'Personal', 'Design', 'Fitness', 'Shopping'];

  String _getImageForCategory(String category) {
    switch (category) {
      case 'Work':
        return 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=3000&q=80';
      case 'Personal':
        return 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=3000&q=80';
      case 'Design':
        return 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=3000&q=80';
      case 'Fitness':
        return 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=3000&q=80';
      case 'Shopping':
        return 'https://images.unsplash.com/photo-1472851294608-062f824d29cc?w=3000&q=80';
      default:
        return 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=3000&q=80';
    }
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // INTENTIONAL BOTTLENECK: Missing const on title text
          Text(
            "Create New Task",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "What needs to be done?",
                      hintStyle: TextStyle(color: Colors.white30),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  dropdownColor: const Color(0xFF161622),
                  underline: const SizedBox(),
                  items: _categories.map((String cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedCategory = val;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (_taskController.text.trim().isNotEmpty) {
                  ref.read(taskListProvider.notifier).addTask(
                        _taskController.text.trim(),
                        _selectedCategory,
                        _getImageForCategory(_selectedCategory),
                      );
                  _taskController.clear();
                }
              },
              child: const Text("Add Task"),
            ),
          )
        ],
      ),
    );
  }
}
