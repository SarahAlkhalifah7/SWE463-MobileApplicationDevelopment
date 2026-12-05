import 'package:flutter/material.dart';

import '../models/child.dart';
import '../models/parent.dart';
import '../models/reward.dart';
import '../services/challenge_service.dart';
import '../services/reward_storage.dart';
import '../services/star_service.dart';
import '../widgets/load_error_view.dart';
import 'reward_form_dialog.dart';

class RewardsManagementScreen extends StatefulWidget {
  const RewardsManagementScreen({super.key, required this.parent});

  final ParentAccount parent;

  @override
  State<RewardsManagementScreen> createState() =>
      _RewardsManagementScreenState();
}

class _RewardsManagementScreenState extends State<RewardsManagementScreen> {
  static const Color purple = Color(0xFF7563E8);
  static const Color darkText = Color(0xFF29283A);
  static const Color border = Color(0xFFE8E3F5);
  static const Color lightPurple = Color(0xFFF2EFFF);
  static const Color lightYellow = Color(0xFFFFF4D6);

  // The child whose rewards are shown (null if the parent has no children)
  Child? _selectedChild;

  List<Reward> _rewards = [];
  int _availableStars = 0;
  int _weeklyDays = 0; // days this week with a completed task
  bool _isLoading = true;
  bool _hasLoadError = false;

  @override
  void initState() {
    super.initState();

    if (widget.parent.children.isNotEmpty) {
      _selectedChild = widget.parent.children.first;
    }

    _loadRewards();
  }

  // Load the selected child's rewards and stars from storage
  Future<void> _loadRewards() async {
    if (_selectedChild == null) {
      setState(() => _isLoading = false);
      return;
    }

    final childId = _selectedChild!.accessCode;

    try {
      final rewards = await RewardStorage.getRewardsForChild(childId);
      final stars = await StarService.getAvailableStars(childId);
      final weeklyDays = await ChallengeService.getCompletedDaysThisWeek(
        childId,
      );

      if (!mounted) return;

      setState(() {
        _rewards = _sortRewards(rewards);
        _availableStars = stars;
        _weeklyDays = weeklyDays;
        _isLoading = false;
        _hasLoadError = false;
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
    setState(() => _isLoading = true);
    _loadRewards();
  }

  // Weekly reward first, then rewards not given yet (cheapest first),
  // and given rewards at the end
  List<Reward> _sortRewards(List<Reward> rewards) {
    rewards.sort((a, b) {
      if (a.isWeekly != b.isWeekly) {
        return a.isWeekly ? -1 : 1;
      }
      if (a.isRedeemed != b.isRedeemed) {
        return a.isRedeemed ? 1 : -1;
      }
      return a.requiredStars.compareTo(b.requiredStars);
    });

    return rewards;
  }

  void _selectChild(Child child) {
    setState(() {
      _selectedChild = child;
      _isLoading = true;
    });

    _loadRewards();
  }

  // Open the reward form. Pass a reward to edit it, or nothing to add one.
  Future<void> _openRewardForm({Reward? reward}) async {
    // Each child has only one weekly reward: the switch is shown only if
    // there is no other weekly reward (or we are editing that one)
    final hasOtherWeekly = _rewards.any(
      (r) => r.isWeekly && r.id != reward?.id,
    );

    final saved = await showDialog<Reward>(
      context: context,
      builder: (_) => RewardFormDialog(
        childId: _selectedChild!.accessCode,
        reward: reward,
        canBeWeekly: !hasOtherWeekly,
      ),
    );

    if (saved != null) {
      _loadRewards();
    }
  }

  // Ask the parent before deleting
  Future<void> _confirmDelete(Reward reward) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete reward?'),
        content: Text('"${reward.title}" will be removed for good.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await RewardStorage.deleteReward(reward.id);
    } catch (error) {
      if (!mounted) return;
      showErrorMessage(
        context,
        'Could not delete the reward. Please try again.',
      );
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('"${reward.title}" deleted')));

    _loadRewards();
  }

  // The parent gives the reward to the child.
  // A normal reward spends stars; the weekly reward is free.
  Future<void> _confirmGive(Reward reward) async {
    final childName = _selectedChild!.name;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Give ${reward.icon} ${reward.title}?'),
        content: Text(
          reward.isWeekly
              ? '$childName finished this week\'s challenge. '
                    'No stars will be used.'
              : '${reward.requiredStars} stars will be used from '
                    "$childName's $_availableStars stars.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E9E5B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Give reward'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // The weekly reward only saves the date, so it can be given
    // again next week. A normal reward is marked as redeemed for good.
    try {
      await RewardStorage.updateReward(
        reward.isWeekly
            ? reward.copyWith(redeemedAt: DateTime.now())
            : reward.copyWith(isRedeemed: true, redeemedAt: DateTime.now()),
      );
    } catch (error) {
      if (!mounted) return;
      showErrorMessage(context, 'Could not give the reward. Please try again.');
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('🎉 $childName got ${reward.title}!')),
    );

    _loadRewards();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF9F0),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rewards',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 20),
                if (_selectedChild == null)
                  _buildNoChildren()
                else if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  _buildChildSelector(),
                  const SizedBox(height: 16),
                  if (_hasLoadError)
                    LoadErrorView(onRetry: _retryLoad)
                  else ...[
                    _buildStarsCard(),
                    const SizedBox(height: 24),
                    _buildRewardsTitle(),
                    const SizedBox(height: 12),
                    if (_rewards.isEmpty)
                      _buildEmptyState()
                    else
                      ..._rewards.map(
                        (reward) => _RewardCard(
                          reward: reward,
                          availableStars: _availableStars,
                          weeklyDays: _weeklyDays,
                          onEdit: () => _openRewardForm(reward: reward),
                          onDelete: () => _confirmDelete(reward),
                          onGive: () => _confirmGive(reward),
                        ),
                      ),
                    const SizedBox(height: 8),
                    _buildAddButton(),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Card showing "Rewards for Sara" with a Switch menu
  Widget _buildChildSelector() {
    final child = _selectedChild!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: lightPurple,
              shape: BoxShape.circle,
            ),
            child: Text(child.avatar, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rewards for',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  child.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (widget.parent.children.length > 1)
            PopupMenuButton<Child>(
              onSelected: _selectChild,
              itemBuilder: (context) => widget.parent.children
                  .map(
                    (c) => PopupMenuItem<Child>(
                      value: c,
                      child: Text('${c.avatar}  ${c.name}'),
                    ),
                  )
                  .toList(),
              child: const Row(
                children: [
                  Text(
                    'Switch',
                    style: TextStyle(
                      color: purple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: purple),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Yellow card: "⭐ 180 stars — Available for Sara's rewards"
  Widget _buildStarsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: lightYellow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Text('⭐', style: TextStyle(fontSize: 36)),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_availableStars stars',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              Text(
                "Available for ${_selectedChild!.name}'s rewards",
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'My Rewards',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(
          '${_rewards.length} ${_rewards.length == 1 ? 'reward' : 'rewards'}',
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildAddButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _openRewardForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Reward'),
        style: ElevatedButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // Shown when the selected child has no rewards yet
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          const Text('🎁', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 14),
          const Text(
            'No rewards yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add a reward for ${_selectedChild!.name} to work towards, '
            'like ice cream or a movie night!',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, height: 1.4),
          ),
        ],
      ),
    );
  }

  // Shown when the parent has not added any children
  Widget _buildNoChildren() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: const Column(
        children: [
          Text('👶', style: TextStyle(fontSize: 48)),
          SizedBox(height: 14),
          Text(
            'Add a child first',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            'Go to Home and add a child, then you can create rewards for them.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// One reward in the list
class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.reward,
    required this.availableStars,
    required this.weeklyDays,
    required this.onEdit,
    required this.onDelete,
    required this.onGive,
  });

  final Reward reward;
  final int availableStars;
  final int weeklyDays;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onGive;

  // Can the parent give this reward now?
  // Weekly: challenge done and not given yet this week.
  // Normal: the child has enough stars.
  bool get _canGive => reward.isWeekly
      ? ChallengeService.isUnlocked(weeklyDays) && !reward.givenThisWeek
      : reward.isAvailable(availableStars);

  // Weekly: progress in days. Normal: progress in stars.
  double get _progress => reward.isWeekly
      ? (weeklyDays / ChallengeService.daysNeeded).clamp(0.0, 1.0)
      : reward.progress(availableStars);

  @override
  Widget build(BuildContext context) {
    final isAvailable = _canGive;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E3F5)),
      ),
      child: Column(
        children: [
          _buildDetails(isAvailable),
          const Divider(height: 24, color: Color(0xFFF0EDF8)),
          _buildActions(isAvailable),
        ],
      ),
    );
  }

  // Edit · Delete · Give row at the bottom of the card.
  // A reward that was already given can only be deleted.
  // Wrap instead of Row: on very narrow phones a button moves to a
  // second line instead of overflowing.
  Widget _buildActions(bool isAvailable) {
    return Wrap(
      alignment: WrapAlignment.spaceAround,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (!reward.isRedeemed)
          TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF7563E8),
            ),
          ),
        TextButton.icon(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Delete'),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
        ),
        if (!reward.isRedeemed)
          TextButton.icon(
            // Disabled (grey) until the child has enough stars
            onPressed: isAvailable ? onGive : null,
            icon: const Icon(Icons.card_giftcard, size: 18),
            label: const Text('Give'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF2E9E5B),
            ),
          ),
      ],
    );
  }

  // Icon, title, stars required, progress bar and status
  Widget _buildDetails(bool isAvailable) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4D6),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(reward.icon, style: const TextStyle(fontSize: 28)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reward.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF29283A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                reward.isWeekly
                    ? '🏆 Weekly challenge · '
                          '${ChallengeService.daysNeeded} days in one week'
                    : '⭐ ${reward.requiredStars} stars required',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 8),

              // Progress bar towards this reward
              if (!reward.isRedeemed && !reward.givenThisWeek)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFEDEAF5),
                    color: isAvailable
                        ? const Color(0xFF2E9E5B)
                        : const Color(0xFF7563E8),
                  ),
                ),
              const SizedBox(height: 8),
              _buildStatus(isAvailable),
            ],
          ),
        ),
      ],
    );
  }

  // "Given ✓", "Ready to redeem" or "20 more stars needed"
  Widget _buildStatus(bool isAvailable) {
    String text;
    Color color;
    Color background;

    if (reward.isRedeemed || reward.givenThisWeek) {
      text = reward.isWeekly ? '✓ Given this week' : '✓ Given';
      color = Colors.grey[700]!;
      background = const Color(0xFFF0F0F0);
    } else if (isAvailable) {
      text = reward.isWeekly ? '✓ Challenge done' : '✓ Ready to redeem';
      color = const Color(0xFF2E9E5B);
      background = const Color(0xFFE6F6EC);
    } else if (reward.isWeekly) {
      text = '$weeklyDays / ${ChallengeService.daysNeeded} days this week';
      color = const Color(0xFFB7791F);
      background = const Color(0xFFFFF4D6);
    } else {
      text = '${reward.starsNeeded(availableStars)} more stars needed';
      color = const Color(0xFFB7791F);
      background = const Color(0xFFFFF4D6);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
