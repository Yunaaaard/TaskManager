import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:task_manager/controllers/task_controller.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/views/add_task.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final taskController = Get.find<TaskController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => AddTaskPage()),
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── HEADER ──
            Text(
              'Welcome',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Here is your task overview.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 20),

            // ── SUMMARY CARDS ──
            Obx(() => Row(
                  children: [
                    _SummaryCard(
                      iconPath: 'assets/icons/tasks.svg',
                      cardColor: const Color.fromARGB(255, 49, 61, 226),
                      title: '${taskController.totalTasks}',
                      subtitle: 'Total Tasks',
                    ),
                    SizedBox(width: 12),
                    _SummaryCard(
                      iconPath: 'assets/icons/task-complete.svg',
                      cardColor: Colors.green,
                      title: '${taskController.completedTasks}',
                      subtitle: 'Completed',
                    ),
                    SizedBox(width: 12),
                    _SummaryCard(
                      iconPath: 'assets/icons/task-pending.svg',
                      cardColor: Colors.orange,
                      title: '${taskController.pendingTasks}',
                      subtitle: 'Pending',
                    ),
                  ],
                )),

            SizedBox(height: 24),

            // ── TASK LIST HEADER ──
            Text(
              'Your Tasks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),

            // ── TASK LIST ──
            Expanded(
              child: Obx(() {
                if (taskController.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                }

                if (taskController.tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt, size: 64, color: Colors.grey[300]),
                        SizedBox(height: 16),
                        Text(
                          'No tasks yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap + to add your first task',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: taskController.tasks.length,
                  separatorBuilder: (_, __) => SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = taskController.tasks[index];
                    return _TaskTile(task: task);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── SUMMARY CARD WIDGET ──
  Widget _SummaryCard({
    String? iconPath,
    IconData? icon,
    required Color cardColor,
    required String title,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 20,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: iconPath != null
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: SvgPicture.asset(
                        iconPath,
                        fit: BoxFit.contain,
                        colorFilter:
                            ColorFilter.mode(cardColor, BlendMode.srcIn),
                      ),
                    )
                  : Icon(icon, size: 22, color: cardColor),
            ),
            SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── TASK LIST TILE WIDGET ──
  Widget _TaskTile({required Task task}) {
    return Dismissible(
      key: Key(task.id.toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => taskController.deleteTask(task.id!),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red[400],
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: () => Get.to(() => AddTaskPage(task: task)),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.08),
                blurRadius: 20,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: () =>
                    taskController.toggleComplete(task.id!, !task.isCompleted),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        task.isCompleted ? Colors.green : Colors.transparent,
                    border: Border.all(
                      color: task.isCompleted ? Colors.green : Colors.grey,
                      width: 2,
                    ),
                  ),
                  child: task.isCompleted
                      ? Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
              SizedBox(width: 14),

              // Title & Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: task.isCompleted ? Colors.grey : Colors.black,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      SizedBox(height: 3),
                      Text(
                        task.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Delete button
              IconButton(
                onPressed: () => taskController.deleteTask(task.id!),
                icon: Icon(Icons.close, size: 18, color: Colors.grey),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── APP BAR ──
  AppBar _appBar() {
    return AppBar(
      title: Text(
        'Task Manager',
        style: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: Colors.white,
      elevation: 0.0,
      centerTitle: true,
    );
  }
}