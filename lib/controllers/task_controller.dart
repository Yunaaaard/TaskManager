import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:task_manager/data/database_helper.dart';
import 'package:task_manager/models/task.dart';

class TaskController extends GetxController {
  final _dbHelper = DatabaseHelper.instance;

  // Reactive state
  final tasks = <Task>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTasks();
  }

  // ── FETCH ALL TASKS ──
  Future<void> fetchTasks() async {
    isLoading.value = true;
    try {
      final result = await _dbHelper.getTasks();
      tasks.assignAll(result);
      debugPrint('Fetched ${result.length} tasks from database');
    } catch (e) {
      debugPrint('Error fetching tasks: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── ADD TASK ──
  Future<void> addTask(String title, String description) async {
    try {
      final task = Task(title: title, description: description);
      final id = await _dbHelper.insertTask(task);
      debugPrint('Task inserted with id: $id');
      await fetchTasks();
    } catch (e) {
      debugPrint('Error adding task: $e');
    }
  }

  // ── UPDATE TASK ──
  Future<void> updateTask(Task task) async {
    try {
      await _dbHelper.updateTask(task);
      debugPrint('Task updated: ${task.id}');
      await fetchTasks();
    } catch (e) {
      debugPrint('Error updating task: $e');
    }
  }

  // ── DELETE TASK ──
  Future<void> deleteTask(int id) async {
    try {
      await _dbHelper.deleteTask(id);
      debugPrint('Task deleted: $id');
      await fetchTasks();
    } catch (e) {
      debugPrint('Error deleting task: $e');
    }
  }

  // ── TOGGLE COMPLETE ──
  Future<void> toggleComplete(int id, bool isCompleted) async {
    try {
      await _dbHelper.toggleTaskComplete(id, isCompleted);
      debugPrint('Task $id toggled to $isCompleted');
      await fetchTasks();
    } catch (e) {
      debugPrint('Error toggling task: $e');
    }
  }

  // ── COMPUTED PROPERTIES ──
  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => tasks.where((t) => !t.isCompleted).length;
}
