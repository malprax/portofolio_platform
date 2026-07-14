import 'package:flutter_test/flutter_test.dart';
import 'package:portofolio_platform/main.dart';

void main() {
  testWidgets('Portfolio app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const PortfolioApp());

    // Menunggu simulasi respons backend dari ProjectProvider.
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Aulia Sabril'), findsOneWidget);
    expect(find.text('Software & Hardware Developer'), findsOneWidget);
  });
}
