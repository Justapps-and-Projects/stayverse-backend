import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stayvers_agent/shared/skeleton.dart';
import 'package:stayvers_agent/shared/keyboard_form_viewport.dart';

void main() {
  testWidgets(
      'compact keyboard layout keeps fields scrollable and CTA reachable',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(360, 800),
        builder: (_, __) => MaterialApp(
                home: BrimSkeleton(
              appBar: AppBar(title: const Text('Form')),
              body: KeyboardFormViewport(
                  child: Column(children: [
                const SizedBox(height: 170),
                const TextField(key: ValueKey('first')),
                const SizedBox(height: 100),
                const TextField(key: ValueKey('last')),
                const Spacer(),
                TextButton(
                    key: const ValueKey('cta'),
                    onPressed: () {},
                    child: const Text('Confirm')),
              ])),
            ))));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const ValueKey('cta'))).bottom,
        lessThanOrEqualTo(640));
    await tester.tap(find.byKey(const ValueKey('last')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.byKey(const ValueKey('last')));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const ValueKey('last'))).bottom,
        lessThanOrEqualTo(360));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.ensureVisible(find.byKey(const ValueKey('cta')));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const ValueKey('cta'))).bottom,
        lessThanOrEqualTo(360));
    expect(tester.takeException(), isNull);
  });
}
