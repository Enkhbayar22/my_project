import 'package:emergency_app/app.dart';
import 'package:emergency_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final variant in [
    (theme: 'light', large: false),
    (theme: 'dark', large: true),
  ]) {
    testWidgets(
        'Дуудлагын бүрэн урсгал (${variant.theme}, том үсэг: ${variant.large})',
        (tester) async {
      tester.view.physicalSize = const Size(1242, 2760);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'auth.onboardingDone': true,
        'settings.themeMode': variant.theme,
        'settings.largeText': variant.large,
      });
      final storage = StorageService(await SharedPreferences.getInstance());
      var now = DateTime(2026, 10, 31, 9, 41);

      await tester.pumpWidget(DergedApp(storage: storage, clock: () => now));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Нүүр -> SOS
      await tester.tap(find.text('SOS'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Юу тохиолдсон бэ?'), findsOneWidget);

      // Шалтгаан сонгох
      await tester.tap(find.text('Цээжээр өвдөх'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Байршил баталгаажуулах'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Хаана очих вэ?'), findsOneWidget);
      expect(find.textContaining('Сүхбаатар дүүрэг, 3-р хороо'), findsOneWidget);

      // Илгээх
      await tester.tap(find.text('Дуудлага илгээх'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Дуудлага хүлээн авлаа'), findsOneWidget);
      expect(find.text('ДУУДЛАГА № 261031-011'.substring(0, 17)),
          findsNothing); // дугаар санамсаргүй тул зөвхөн угтварыг шалгана
      expect(find.textContaining('ДУУДЛАГА № 261031-'), findsOneWidget);

      // Баг хуваарилах
      now = now.add(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Тусламжийн багийг хуваарилж байна'), findsOneWidget);

      // Замд гарсан -> автоматаар Тусламж замдаа
      now = now.add(const Duration(seconds: 6));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Тусламж замдаа'), findsOneWidget);
      expect(find.text('Замд гарсан'), findsOneWidget);

      // Анхны тусламжийн заавар
      await tester.tap(find.text('Анхны тусламжийн заавар'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Цээжээр өвдөх үед'), findsOneWidget);
      await tester.tap(find.byTooltip('Буцах'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Нүүр рүү буцаад Түүх табыг шалгах
      await tester.tap(find.byTooltip('Буцах'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Түүх'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Ирэх явцыг харах'), findsOneWidget);
      expect(find.text('ӨНӨӨДӨР'), findsOneWidget);

      // Тохиргоо
      await tester.tap(find.text('Нүүр'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Харагдах горим'), findsOneWidget);
      expect(find.text(variant.large ? 'Идэвхтэй' : 'Идэвхгүй'), findsOneWidget);

      // Апп-ыг салгаж timer-уудыг цэвэрлэнэ.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
