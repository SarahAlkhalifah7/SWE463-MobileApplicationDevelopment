import 'dart:io';

import 'package:flutter/material.dart';

import '../models/child.dart';
import '../models/reward.dart';
import '../services/child_service.dart';
import '../services/star_service.dart';
import '../services/streak_service.dart';
import '../services/task_storage.dart';
import '../widgets/load_error_view.dart';

// The child's own profile: character, stars, streak, this week's tasks,
// and a button to leave Child Mode.
class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({
    super.key,
    required this.child,
    required this.onChildUpdated,
  });

  final Child child;

  // Tells Child Mode that the child changed (new character)
  final ValueChanged<Child> onChildUpdated;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  static const Color purple = Color(0xFF7563E8);
  static const Color darkText = Color(0xFF29283A);
  static const Color border = Color(0xFFE8E3F5);
  static const Color lightPurple = Color(0xFFF2EFFF);

  int _stars = 0;
  int _streak = 0;
  int _doneThisWeek = 0;
  bool _isLoading = true;
  bool _hasLoadError = false;
  bool _isSavingAvatar = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final childId = widget.child.accessCode;

    try {
      final stars = await StarService.getAvailableStars(childId);
      final streak = await StreakService.getCurrentStreak(childId);
      final tasks = await TaskStorage.getTasksForChild(childId);

      // Completions since Monday (a daily task done 3 times counts 3)
      final weekStart = Reward.startOfWeek(DateTime.now());
      final doneThisWeek = tasks
          .expand((task) => task.completionHistory)
          .where((date) => !date.isBefore(weekStart))
          .length;

      if (!mounted) return;

      setState(() {
        _stars = stars;
        _streak = streak;
        _doneThisWeek = doneThisWeek;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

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
    _loadProfile();
  }

  Future<void> _chooseAvatar(String avatar) async {
    if (avatar == widget.child.avatar && widget.child.photoPath == null) {
      return;
    }

    setState(() => _isSavingAvatar = true);

    try {
      final updatedChild = await ChildService.changeAvatar(
        widget.child,
        avatar,
      );

      if (!mounted) return;

      widget.onChildUpdated(updatedChild);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Your new character: $avatar')));
    } catch (error) {
      if (!mounted) return;
      showErrorMessage(context, 'Could not save your character. Try again.');
    } finally {
      if (mounted) setState(() => _isSavingAvatar = false);
    }
  }

  // Go back to the Welcome screen (Parent / Child mode choice)
  void _exitChildMode() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF9F0),
        body: Center(child: CircularProgressIndicator(color: purple)),
      );
    }

    if (_hasLoadError) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF9F0),
        body: LoadErrorView(onRetry: _retryLoad),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _sectionTitle('Your progress'),
          Row(
            children: [
              Expanded(
                child: _StatBox(icon: '⭐', value: '$_stars', label: 'Stars'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  icon: '🔥',
                  value: '$_streak',
                  label: _streak == 1 ? 'Day streak' : 'Days streak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  icon: '✅',
                  value: '$_doneThisWeek',
                  label: 'Done this week',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionTitle('Choose your character'),
          _buildAvatarPicker(),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: _exitChildMode,
            icon: const Icon(Icons.logout),
            label: const Text('Exit Child Mode'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade200),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final child = widget.child;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightPurple,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: border, width: 2),
            ),
            child: child.photoPath != null
                ? ClipOval(
                    child: Image.file(
                      File(child.photoPath!),
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                      // If the photo was removed from the phone,
                      // show the character instead
                      errorBuilder: (context, error, stackTrace) => Text(
                        child.avatar,
                        style: const TextStyle(fontSize: 46),
                      ),
                    ),
                  )
                : Text(child.avatar, style: const TextStyle(fontSize: 46)),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Code: ${child.accessCode}',
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: darkText,
        ),
      ),
    );
  }

  Widget _buildAvatarPicker() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: ChildService.avatars.map((avatar) {
          final isSelected =
              widget.child.photoPath == null && widget.child.avatar == avatar;

          return Semantics(
            button: true,
            selected: isSelected,
            label: 'Character $avatar',
            child: GestureDetector(
              onTap: _isSavingAvatar ? null : () => _chooseAvatar(avatar),
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? lightPurple : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? purple : border,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: Text(avatar, style: const TextStyle(fontSize: 30)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.icon,
    required this.value,
    required this.label,
  });

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E3F5)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
