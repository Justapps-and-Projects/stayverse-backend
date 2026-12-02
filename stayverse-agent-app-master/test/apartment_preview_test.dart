import 'dart:convert';
import 'dart:io';
import 'package:stayvers_agent/core/config/dependecies.dart';
import 'package:stayvers_agent/core/route/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stayvers_agent/feature/apartmentOwner/controller/apartment_advert_notifier.dart';
import 'package:stayvers_agent/feature/apartmentOwner/controller/image_picker_controller.dart';
import 'package:stayvers_agent/feature/apartmentOwner/controller/create_apartment_controller.dart';
import 'package:stayvers_agent/feature/apartmentOwner/model/data/create_apartment_request.dart';
import 'package:stayvers_agent/feature/apartmentOwner/model/dataSource/network/apartment_network_service.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/page/new_advert_preview_page.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/image_picker_ui_state.dart';

class _Navigation extends NavigationService {
  @override
  bool canPop() => false;
}

class _Network extends Mock implements ApartmentNetworkService {}

class _Controller extends CreateApartmentController {
  _Controller() : super(_Network());
  CreateApartmentRequest? received;
  @override
  Future<bool> createApartment(CreateApartmentRequest request) async {
    received = request;
    return false; // No navigation or production request in this regression test.
  }
}

void main() {
  testWidgets(
      'preview retains the selected gallery and Post dispatches its photos',
      (tester) async {
    locator.registerSingleton<NavigationService>(_Navigation());
    addTearDown(() => locator.unregister<NavigationService>());
    final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('stayverse-preview-')))!;
    addTearDown(() => tester.runAsync(() => directory.delete(recursive: true)));
    final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jF7sAAAAASUVORK5CYII=');
    final first = (await tester.runAsync(
        () => File('${directory.path}/one.png').writeAsBytes(bytes)))!;
    final second = (await tester.runAsync(
        () => File('${directory.path}/two.png').writeAsBytes(bytes)))!;
    final controller = _Controller();
    final container = ProviderContainer(
        overrides: [apartmentController.overrideWith((ref) => controller)]);
    addTearDown(container.dispose);
    final notifier = container.read(createApartmentAdvert.notifier);
    notifier.locationController.text = 'Synthetic address';
    notifier.apartmentNameController.text = 'Synthetic apartment';
    notifier.detailsController.text = 'Synthetic description';
    notifier.updateStateFromControllers();
    container.read(createApartmentImagePicker.notifier).setApartmentImages([
      ImageFile(
          path: first.path,
          size: bytes.length,
          name: 'one.png',
          isManagedCopy: true),
      ImageFile(
          path: second.path,
          size: bytes.length,
          name: 'two.png',
          isManagedCopy: true),
    ]);
    final snapshot = container.read(createApartmentAdvert);
    // Simulate provider state being changed after navigation. Preview owns its snapshot.
    container.read(createApartmentImagePicker.notifier).setApartmentImages([]);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: ScreenUtilInit(
            designSize: const Size(360, 800),
            builder: (_, __) =>
                MaterialApp(home: NewAdvertPreviewPage(draft: snapshot)))));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(
        find.byWidgetPredicate(
            (widget) => widget is Image && widget.image is ResizeImage),
        findsWidgets);
    final post = find.text('Post Advert');
    // Keep this tied to the actual CTA label used by the screen.
    final button = post.evaluate().isNotEmpty ? post : find.text('Post');
    await tester.ensureVisible(button);
    await tester.runAsync(() async {
      await tester.tap(button);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    expect(controller.received?.apartmentImages?.length, 2);
    expect(controller.received?.address, 'Synthetic address');
  });
}
