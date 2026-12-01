import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskarro/widgets/load_error_view.dart';

void main() {
  testWidgets('shows the error and calls onRetry when tapped', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LoadErrorView(onRetry: () => retried = true)),
      ),
    );

    expect(find.text('Could not load data'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
