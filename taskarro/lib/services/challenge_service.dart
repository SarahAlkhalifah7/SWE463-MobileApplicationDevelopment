import '../models/reward.dart';
import '../models/task.dart';
import 'task_storage.dart';

// The weekly challenge: complete at least one task on 5 different days
// in the same week (Monday to Sunday) to unlock the weekly reward.
class ChallengeService {
  static const int daysNeeded = 5;

  // Days this week on which the child completed at least one task
  static int completedDaysThisWeek(List<Task> tasks) {
    final weekStart = Reward.startOfWeek(DateTime.now());

    return tasks.completionDays.where((day) => !day.isBefore(weekStart)).length;
  }

  static Future<int> getCompletedDaysThisWeek(String childId) async {
    final tasks = await TaskStorage.getTasksForChild(childId);

    return completedDaysThisWeek(tasks);
  }

  static bool isUnlocked(int completedDays) => completedDays >= daysNeeded;
}
