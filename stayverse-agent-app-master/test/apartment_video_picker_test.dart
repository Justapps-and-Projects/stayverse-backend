import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stayvers_agent/feature/apartmentOwner/controller/apartment_advert_notifier.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/component/apartment_video_picker.dart';

void main() {
  testWidgets(
      'video selection blocks the form until a cancelled chooser completes',
      (tester) async {
    final pending = Completer<XFile?>();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            home: Scaffold(
                body:
                    ApartmentVideoPicker(chooseVideo: () => pending.future)))));
    await tester.tap(find.text('Add video'));
    await tester.pump();
    expect(container.read(createApartmentVideoBusy), isTrue);
    expect(find.text('Checking video…'), findsOneWidget);
    pending.complete(null);
    await tester.pumpAndSettle();
    expect(container.read(createApartmentVideoBusy), isFalse);
    expect(find.text('Add video'), findsOneWidget);
  });

  testWidgets('chooser failure releases the form and allows another attempt',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            home: Scaffold(
                body: ApartmentVideoPicker(
                    chooseVideo: () => Future<XFile?>.error(
                        StateError('synthetic picker failure')))))));
    await tester.tap(find.text('Add video'));
    await tester.pumpAndSettle();
    expect(container.read(createApartmentVideoBusy), isFalse);
    expect(find.textContaining('Unable to open this video'), findsOneWidget);
    expect(
        tester
            .widget<OutlinedButton>(
                find.byWidgetPredicate((widget) => widget is OutlinedButton))
            .onPressed,
        isNotNull);
  });
}
