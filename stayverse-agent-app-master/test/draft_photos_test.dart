import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stayvers_agent/feature/apartmentOwner/model/data/draft_photos.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/image_picker_ui_state.dart';

void main() {
  late Directory root;
  late DraftPhotoStore store;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('stayverse-photo-test-');
    store = DraftPhotoStore(directory: () async => root);
  });
  tearDown(() => root.delete(recursive: true));
  test('draft copies survive loss of picker cache and remain uploadable',
      () async {
    final source =
        await File('${root.path}/source.png').writeAsBytes([1, 2, 3]);
    final first = await store.save(XFile(source.path));
    final second = await store.save(XFile(source.path));
    await source.delete();
    final parts = await prepareApartmentPhotos([first, second]);
    expect(parts.length, 2);
    expect(first.isManagedCopy, isTrue);
    expect(parts.first.contentType.toString(), 'image/png');
  });
  test('cleanup never deletes original gallery files', () async {
    final original = await File('${root.path}/original.png').writeAsBytes([1]);
    await store.remove(ImageFile(
        path: original.path,
        name: 'original.png',
        size: 1,
        isManagedCopy: true));
    expect(await original.exists(), isTrue);
    final copy = await store.save(XFile(original.path));
    await store.remove(copy);
    expect(await copy.localFile.exists(), isFalse);
    expect(await original.exists(), isTrue);
  });
  test('file URI paths are normalized without losing the selected photo',
      () async {
    final file = await File('${root.path}/space photo.png').writeAsBytes([1]);
    final image =
        ImageFile(path: file.uri.toString(), name: 'space photo.png', size: 1);
    final parts = await prepareApartmentPhotos([image, image]);
    expect(parts.length, 2);
  });
  test(
      'missing photos fail visibly rather than silently posting an incomplete gallery',
      () async {
    final file = await File('${root.path}/photo.png').writeAsBytes([1]);
    final good = ImageFile(path: file.path, name: 'photo.png', size: 1);
    final missing = ImageFile(
        path: '${root.path}/missing.png', name: 'missing.png', size: 1);
    await expectLater(prepareApartmentPhotos([good, good, missing]),
        throwsA(isA<DraftPhotoException>()));
  });
  test('unsupported photos are rejected before upload', () async {
    final file = await File('${root.path}/photo.gif').writeAsBytes([1]);
    await expectLater(
        store.save(XFile(file.path)), throwsA(isA<DraftPhotoException>()));
  });
}
