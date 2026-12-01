import '../models/child.dart';
import '../models/parent.dart';
import 'account_storage.dart';
import 'reward_storage.dart';
import 'task_storage.dart';

// Child operations that change more than one storage at once.
class ChildService {
  // Characters a child can choose (same as in Add Child)
  static const List<String> avatars = ['🐰', '🐼', '🦊', '🐱', '🐻'];

  // Removes the child from the parent's account and deletes their
  // tasks and rewards, so no data is left behind.
  // Returns the updated parent so the screens can refresh.
  static Future<ParentAccount> deleteChild(
    ParentAccount parent,
    Child child,
  ) async {
    final updatedParent = ParentAccount(
      name: parent.name,
      email: parent.email,
      password: parent.password,
      children: parent.children
          .where((c) => c.accessCode != child.accessCode)
          .toList(),
    );

    await AccountStorage.updateAccount(updatedParent);
    await TaskStorage.deleteTasksForChild(child.accessCode);
    await RewardStorage.deleteRewardsForChild(child.accessCode);

    return updatedParent;
  }

  // The child picks a new character in Child Mode.
  // The child only knows its access code, so we find the parent account
  // that has this child and save the change there.
  static Future<Child> changeAvatar(Child child, String avatar) async {
    final updatedChild = Child(
      name: child.name,
      avatar: avatar,
      accessCode: child.accessCode,
      // A chosen character replaces the photo
      photoPath: null,
    );

    final accounts = await AccountStorage.getAccounts();

    for (final account in accounts) {
      final index = account.children.indexWhere(
        (c) => c.accessCode == child.accessCode,
      );

      if (index != -1) {
        account.children[index] = updatedChild;
        await AccountStorage.updateAccount(account);
        return updatedChild;
      }
    }

    throw StateError('Child not found');
  }
}
