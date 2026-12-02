import 'package:emergency_app/app.dart';
import 'package:emergency_app/models/call_record.dart';
import 'package:emergency_app/models/emergency_type.dart';
import 'package:emergency_app/models/health_profile.dart';
import 'package:emergency_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<StorageService> _storage(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return StorageService(await SharedPreferences.getInstance());
}

void main() {
  testWidgets('Анх нээхэд танилцуулга харагдана', (tester) async {
    tester.view.physicalSize = const Size(1242, 2760);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final storage = await _storage({});
    await tester.pumpWidget(DergedApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Тусламжийг\nилүү ойртуулъя.'), findsOneWidget);
    expect(find.text('Эхлэх'), findsOneWidget);
  });

  testWidgets('Танилцуулгын дараа Нүүр, SOS, табууд харагдана', (tester) async {
    tester.view.physicalSize = const Size(1242, 2760);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final storage = await _storage({'auth.onboardingDone': true});
    await tester.pumpWidget(DergedApp(storage: storage));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Тусламж хэрэгтэй юу?'), findsOneWidget);
    expect(find.text('СБД, 3-р хороо, 12-р байр'), findsOneWidget);
    expect(find.text('Нүүр'), findsOneWidget);

    await tester.tap(find.text('Түүх'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Дуудлагын түүх'), findsOneWidget);
    expect(find.text('Осол, гэмтэл'), findsOneWidget);

    await tester.tap(find.text('Профайл'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Бат-Эрдэнэ'), findsOneWidget);
    expect(find.text('A (II) Rh+'), findsOneWidget);
  });

  test('Дуудлагын төлөв цагаас хамаарч өөрчлөгдөнө', () {
    final created = DateTime(2026, 10, 31, 9, 41);
    final call = CallRecord(
      id: '261031-014',
      type: EmergencyType.chestPain,
      addressShort: 'СБД, 3-р хороо, 12-р байр',
      addressLine1: '',
      addressLine2: '',
      details: '',
      createdAt: created,
      teamName: 'Тусламжийн баг №14',
      vehicle: 'Түргэн тусламж • 12-34 УБА',
      travelSeconds: 540,
    );
    expect(call.statusAt(created), CallStatus.received);
    expect(call.statusAt(created.add(const Duration(seconds: 5))),
        CallStatus.assigning);
    final enRoute = created.add(const Duration(seconds: 10));
    expect(call.statusAt(enRoute), CallStatus.enRoute);
    expect(call.etaLabel(enRoute), '7–10');
    expect(call.statusAt(created.add(const Duration(minutes: 20))),
        CallStatus.completed);
  });

  test('Профайлын нас ба товчлол', () {
    final p = HealthProfile.sample;
    expect(p.initials, 'БЭ');
    expect(p.ageAt(DateTime(2026, 11, 20)), 34);
  });
}
