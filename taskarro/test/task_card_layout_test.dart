import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskarro/models/child.dart';
import 'package:taskarro/models/parent.dart';
import 'package:taskarro/models/reward.dart';
import 'package:taskarro/models/task.dart';
import 'package:taskarro/screens/rewards_management.dart';
import 'package:taskarro/screens/task_management.dart';
import 'package:taskarro/services/reward_storage.dart';
import 'package:taskarro/services/task_storage.dart';

// Checks that the Tasks and Rewards screens do not overflow on a small
// phone (320 points wide). The task card overflowed on an iPhone during
// manual testing, so these tests keep it from coming back.
void main() {
  // Tests normally draw every letter as a wide square. Load the real
  // Roboto font that Android uses, so text has the same size as on a phone.
  setUpAll(() async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    final loader = FontLoader('Roboto');
    for (final file in ['Regular', 'Medium', 'Bold']) {
      final bytes = File('$fonts/Roboto-$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  });

  final child = Child(name: 'jojo', avatar: '🐼', accessCode: '5186');
  final parent = ParentAccount(
    name: 'Test',
    email: 'test@test.com',
    password: '123456',
    children: [child],
  );

  // Shows [screen] on a 320 x 700 phone screen
  Future<void> showOnSmallPhone(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('task cards do not overflow on a small phone', (tester) async {
    // A completed, repeating task has the widest card
    await TaskStorage.addTask(
      Task(
        id: '1',
        childId: '5186',
        title: 'Brush teeth every morning',
        stars: 20,
        recurrence: TaskRecurrence.daily,
      )..markCompleted(),
    );

    await showOnSmallPhone(tester, TaskManagementScreen(parent: parent));

    expect(find.text('✓ Completed'), findsOneWidget);
    // A layout overflow is reported as an exception during the test
    expect(tester.takeException(), isNull);
  });

  testWidgets('reward cards do not overflow on a small phone', (tester) async {
    await RewardStorage.addReward(
      Reward(
        id: 'w',
        childId: '5186',
        title: 'Trip to the park',
        icon: '🎢',
        requiredStars: 0,
        isWeekly: true,
      ),
    );
    await RewardStorage.addReward(
      Reward(
        id: 'r',
        childId: '5186',
        title: 'Ice cream',
        icon: '🍦',
        requiredStars: 500,
      ),
    );

    await showOnSmallPhone(tester, RewardsManagementScreen(parent: parent));

    expect(find.text('Trip to the park'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
