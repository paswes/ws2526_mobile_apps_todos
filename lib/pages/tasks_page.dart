import 'package:flutter/material.dart';
import 'package:scratch_todos/models/todo.dart';
import 'package:scratch_todos/pages/add_edit_todo_page.dart';
import 'package:scratch_todos/widgets/todo_list_widget.dart';

class TasksPage extends StatefulWidget {
  final List<Todo> todos;
  final List<String> categories;
  final Function(Todo) onAddTodo;
  final Function(Todo) onUpdateTodo;
  final Function(String) onDeleteTodo;
  final Function(String) onToggleCompletion;

  const TasksPage({
    super.key,
    required this.todos,
    required this.categories,
    required this.onAddTodo,
    required this.onUpdateTodo,
    required this.onDeleteTodo,
    required this.onToggleCompletion,
  });

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Todo> _getFilteredTodos(String filter) {
    var filtered = widget.todos;

    if (_selectedCategory != 'All') {
      filtered = filtered
          .where((todo) => todo.category == _selectedCategory)
          .toList();
    }

    switch (filter) {
      case 'active':
        filtered = filtered.where((todo) => !todo.isCompleted).toList();
        break;
      case 'completed':
        filtered = filtered.where((todo) => todo.isCompleted).toList();
        break;
      case 'all':
      default:
        break;
    }

    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tasks',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        toolbarHeight: 80,
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade900
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade800
                      : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: Colors.grey.shade600,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Active'),
                  Tab(text: 'Done'),
                ],
              ),
            ),
          ),

          // Category Filter
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: widget.categories.length,
              itemBuilder: (context, index) {
                final category = widget.categories[index];
                final isSelected = _selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      }
                    },
                    showCheckmark: false,
                    backgroundColor: Colors.transparent,
                    selectedColor: Theme.of(context).colorScheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey.shade600,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.shade300,
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                TodoListWidget(
                  todos: _getFilteredTodos('all'),
                  onToggleCompletion: widget.onToggleCompletion,
                  onDeleteTodo: widget.onDeleteTodo,
                  onEditTodo: widget.onUpdateTodo,
                ),
                TodoListWidget(
                  todos: _getFilteredTodos('active'),
                  onToggleCompletion: widget.onToggleCompletion,
                  onDeleteTodo: widget.onDeleteTodo,
                  onEditTodo: widget.onUpdateTodo,
                ),
                TodoListWidget(
                  todos: _getFilteredTodos('completed'),
                  onToggleCompletion: widget.onToggleCompletion,
                  onDeleteTodo: widget.onDeleteTodo,
                  onEditTodo: widget.onUpdateTodo,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditTodoPage(
                categories: widget.categories.where((c) => c != 'All').toList(),
                onSave: widget.onAddTodo,
              ),
            ),
          );
        },
        elevation: 2,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
