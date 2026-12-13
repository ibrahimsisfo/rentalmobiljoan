import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:jogarr/main.dart';
import 'package:jogarr/state/app_state.dart';

void main() {
  testWidgets('RentCar app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const RentCarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RentCar'), findsWidgets);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Daftar Mobil'), findsWidgets);
  });
}
