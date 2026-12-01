import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskarro/models/child.dart';
import 'package:taskarro/models/parent.dart';
import 'package:taskarro/models/reward.dart';
import 'package:taskarro/models/task.dart';
import 'package:taskarro/services/account_storage.dart';
import 'package:taskarro/services/child_service.dart';
import 'package:taskarro/services/reward_storage.dart';
import 'package:taskarro/services/task_storage.dart';

void main() {
  final sara = Child(name: 'Sara', avatar: '🐰', accessCode: '1111');
  final omar = Child(name: 'Omar', avatar: '🦊', accessCode: '2222');

  late ParentAccount parent;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    parent = ParentAccount(
      name: 'Test Parent',
      email: 'test@test.com',
      password: '123456',
      children: [sara, omar],
    );
    await AccountStorage.createAccount(parent);

    for (final child in [sara, omar]) {
      await TaskStorage.addTask(
        Task(
          id: 't${child.accessCode}',
          childId: child.accessCode,
          title: 'Homework',
          stars: 10,
        ),
      );
      await RewardStorage.addReward(
        Reward(
          id: 'r${child.accessCode}',
          childId: child.accessCode,
          title: 'Ice Cream',
          requiredStars: 50,
        ),
      );
    }
  });

  test('deleting a child also deletes their tasks and rewards', () async {
    final updated = await ChildService.deleteChild(parent, sara);

    expect(updated.children.map((c) => c.name), ['Omar']);

    // Saved account no longer has Sara
    final saved = (await AccountStorage.getAccounts()).first;
    expect(saved.children.map((c) => c.name), ['Omar']);

    // Sara's data is gone, Omar's data is still there
    expect(await TaskStorage.getTasksForChild('1111'), isEmpty);
    expect(await RewardStorage.getRewardsForChild('1111'), isEmpty);
    expect(await TaskStorage.getTasksForChild('2222'), hasLength(1));
    expect(await RewardStorage.getRewardsForChild('2222'), hasLength(1));
  });

  test('changing the avatar is saved in the parent account', () async {
    final updated = await ChildService.changeAvatar(sara, '🐼');

    expect(updated.avatar, '🐼');
    expect(updated.accessCode, '1111');

    final saved = (await AccountStorage.getAccounts()).first;
    expect(saved.children.first.avatar, '🐼');
    expect(saved.children.last.avatar, '🦊'); // Omar unchanged
  });
}
