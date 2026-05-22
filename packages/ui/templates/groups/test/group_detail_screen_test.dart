import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groups/groups.dart';

void main() {
  testWidgets('renders with loading state', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: GroupDetailScreen(groupId: 'test-id'),
        ),
      ),
    );
    // Initially shows loading indicator
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
