import 'package:flutter_test/flutter_test.dart';
import 'package:volei/main.dart';

void main() {
  testWidgets('app inicia', (tester) async {
    await tester.pumpWidget(const MainApp());
    expect(find.byType(MainApp), findsOneWidget);
  });
}
