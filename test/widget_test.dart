import 'package:flutter_test/flutter_test.dart';
import 'package:lensvault/main.dart';

void main() {
  testWidgets('LensVaultApp renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const LensVaultApp());
    expect(find.text('Selamat Datang'), findsOneWidget);
  });
}