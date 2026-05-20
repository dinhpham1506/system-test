import 'package:flutter_test/flutter_test.dart';
import 'package:retail_app/app.dart';
import 'package:retail_app/core/network/api_client.dart';

void main() {
  testWidgets('App loads login screen', (WidgetTester tester) async {
    await tester.pumpWidget(RetailApp(apiClient: ApiClient()));
    await tester.pumpAndSettle();
    expect(find.text('retail_app'), findsOneWidget);
  });
}
