
import 'package:flutter_test/flutter_test.dart';
import 'package:sentuhan_stories/main.dart';

void main() {
  testWidgets('Aplikasi SENTUHAN.STORIES dapat dibuat', (WidgetTester tester) async {
    await tester.pumpWidget(const SentuhanStoriesApp());
  });
}
