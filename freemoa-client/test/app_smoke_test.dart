import 'package:flutter_test/flutter_test.dart';
import 'package:web_server_project/app/app.dart';

void main() {
  testWidgets('renders login page', (tester) async {
    await tester.pumpWidget(const FreemoaApp());
    await tester.pumpAndSettle();

    expect(find.text('Freemoa'), findsOneWidget);
    expect(find.text('로그인'), findsOneWidget);
    expect(find.text('이메일'), findsOneWidget);
    expect(find.text('비밀번호'), findsOneWidget);
  });
}
