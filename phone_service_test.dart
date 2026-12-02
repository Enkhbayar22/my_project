import 'package:emergency_app/services/phone_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('phone calls are disabled for every number', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: PhoneService.messengerKey,
        home: const Scaffold(body: SizedBox()),
      ),
    );

    final result = await PhoneService.call('103');
    await tester.pump();

    expect(result, isFalse);
    expect(
      find.text(
        'Туршилтын горим: 103 руу дуудлага симуляцлагдлаа. Бодит дуудлага хийгдээгүй.',
      ),
      findsOneWidget,
    );
  });
}
