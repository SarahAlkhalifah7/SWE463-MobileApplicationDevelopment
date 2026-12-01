import 'package:flutter/material.dart';

import '../models/child.dart';
import '../models/reward.dart';
import '../models/task.dart';
import '../services/challenge_service.dart';
import '../services/reward_storage.dart';
import '../services/task_storage.dart';
import '../widgets/load_error_view.dart';

class ChildChallengesScreen extends StatefulWidget {
  const ChildChallengesScreen({
    super.key,
    required this.child,
  });

  final Child child;

  @override
  State<ChildChallengesScreen> createState() =>
      _ChildChallengesScreenState();
}

class _ChildChallengesScreenState
    extends State<ChildChallengesScreen> {
  List<Task> _tasks = [];
  Reward? _weeklyReward; // set by the parent (null if none)
  bool _isLoading = true;
  bool _hasLoadError = false;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await TaskStorage.getTasksForChild(
        widget.child.accessCode,
      );
      final weeklyReward = await RewardStorage.getWeeklyReward(
        widget.child.accessCode,
      );

      if (!mounted) return;

      setState(() {
        _tasks = tasks;
        _weeklyReward = weeklyReward;
        _isLoading = false;
      });
  
    } catch (error) {
      if (!mounted) return;

      // Stop the spinner and show an error with a "Try again" button
      setState(() {
        _isLoading = false;
        _hasLoadError = true;
      });
    }
  }

  void _retryLoad() {
    setState(() {
      _isLoading = true;
      _hasLoadError = false;
    });
    _loadTasks();
  }

  // Days this week with at least one completed task (from task history)
  int get _completedDaysThisWeek => ChallengeService.completedDaysThisWeek(
    _tasks,
  ).clamp(0, ChallengeService.daysNeeded);

  // Title and message of the weekly reward card
  (String, String) _rewardTexts(int completedDays) {
    final reward = _weeklyReward;
    final daysLeft = ChallengeService.daysNeeded - completedDays;

    if (reward == null) {
      return (
        'No weekly reward yet',
        'Ask your parent to add a weekly challenge reward!',
      );
    }
    final name = '${reward.icon} ${reward.title}';

    if (reward.givenThisWeek) {
      return ('You got $name!', 'Great week! A new challenge starts Monday.');
    }
    if (ChallengeService.isUnlocked(completedDays)) {
      return ('Challenge completed!', 'You unlocked $name. Tell your parent!');
    }
    return (
      'Reward waiting: $name',
      'Complete $daysLeft more day(s) to unlock it.',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF9F0),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF7563E8),
          ),
        ),
      );
    }

    if (_hasLoadError) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF9F0),
        body: LoadErrorView(onRetry: _retryLoad),
      );
    }

    final completedDays = _completedDaysThisWeek;
    final progress = completedDays / ChallengeService.daysNeeded;
    final (rewardTitle, rewardMessage) = _rewardTexts(completedDays);

    // No AppBar here: Child Mode already shows one for every tab
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Challenge',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF292640),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Keep going, ${widget.child.name}!',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),

            Card(
              color: const Color(0xFFEDE8FF),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text(
                          '🔥',
                          style: TextStyle(fontSize: 36),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Complete ${ChallengeService.daysNeeded} days this week',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF292640),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Weekly progress',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF292640),
                      ),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      borderRadius: BorderRadius.circular(10),
                      backgroundColor: Colors.white,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(
                        Color(0xFF7563E8),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$completedDays of ${ChallengeService.daysNeeded} days completed',
                      style: const TextStyle(
                        color: Color(0xFF7563E8),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Card(
              color: const Color(0xFFFFEEB5),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Text(
                      '🏆',
                      style: TextStyle(fontSize: 40),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            rewardTitle,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF292640),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            rewardMessage,
                            style: const TextStyle(
                              color: Color(0xFF6E6240),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Current streak',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292640),
              ),
            ),
            const SizedBox(height: 12),

            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(
                  color: Color(0xFFE5DFFF),
                ),
              ),
              child: ListTile(
                leading: const Text(
                  '🔥',
                  style: TextStyle(fontSize: 32),
                ),
                title: Text(
                  '$completedDays day streak',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Complete tasks to keep building your streak!',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}