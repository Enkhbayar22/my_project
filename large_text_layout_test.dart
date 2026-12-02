import 'package:emergency_app/app.dart';
import 'package:emergency_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Нарийн утас (360pt) дээр "Том үсэг" асаалттай үед overflow гарахгүй.
void main() {
  Future<void> go(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('Табууд том үсэгтэй', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({
      'auth.onboardingDone': true,
      'settings.largeText': true,
      'settings.themeMode': 'dark',
    });
    final storage = StorageService(await SharedPreferences.getInstance());
    await tester.pumpWidget(DergedApp(storage: storage));
    await go(tester);
    await tester.scrollUntilVisible(
      find.text('103 руу шууд залгах'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Шуурхай сонголт'), findsOneWidget);

    await tester.tap(find.text('Тусламж'));
    await go(tester);
    expect(find.text('Анхны тусламж'), findsWidgets);
    await tester.ensureVisible(find.text('Осол, гэмтэл'));
    await tester.pump();
    await tester.tap(find.text('Осол, гэмтэл'));
    await go(tester);
    expect(find.text('Осол, гэмтлийн үед'), findsOneWidget);

    await tester.tap(find.text('Профайл'));
    await go(tester);
    expect(find.text('Эрүүл мэндийн профайл'), findsOneWidget);
    await tester.tap(find.byTooltip('Мэдээлэл засах'));
    await go(tester);
    expect(find.text('Мэдээлэл засах'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Эхлэл, нэвтрэх, бүртгүүлэх том үсэгтэй', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({'settings.largeText': true});
    final storage = StorageService(await SharedPreferences.getInstance());
    await tester.pumpWidget(DergedApp(storage: storage));
    await go(tester);

    await tester.tap(find.text('Эхлэх'));
    await go(tester);
    expect(find.text('Тавтай морил.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Бүртгүүлэх'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(find.text('Бүртгүүлэх'));
    await go(tester);
    expect(find.text('Бүртгэл үүсгэх'), findsOneWidget);

    // Бүртгүүлэх: нэр, утас, нууц үг
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Бат-Эрдэнэ');
    await tester.enterText(fields.at(1), '99112233');
    await tester.enterText(fields.at(2), 'nuuts1234');
    await tester.enterText(fields.at(3), 'nuuts1234');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Бүртгүүлэх').last);
    await go(tester);
    await go(tester);
    expect(find.text('Тусламж хэрэгтэй юу?'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });
}
