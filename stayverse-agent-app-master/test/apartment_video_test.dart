import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stayvers_agent/feature/apartmentOwner/model/data/apartment_video.dart';
import 'package:stayvers_agent/feature/apartmentOwner/model/data/create_apartment_request.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/apartment_advert_state.dart';

void main() {
  ApartmentVideo draft(
          {String name = 'tour.mp4',
          int bytes = 100,
          Duration duration = const Duration(seconds: 42)}) =>
      ApartmentVideo(
          path: '/unused-fixture',
          name: name,
          bytes: bytes,
          duration: duration);

  test('accepts 42 seconds exactly and rejects even one millisecond longer',
      () {
    expect(draft().validationError, isNull);
    expect(draft(duration: const Duration(milliseconds: 42001)).validationError,
        isNotNull);
    expect(draft(duration: Duration.zero).validationError, isNotNull);
  });
  test(
      'rejects unsupported/empty/oversize uploads, accepts MOV and 50 MB boundary',
      () {
    expect(draft(name: 'tour.MOV').validationError, isNull);
    expect(draft(name: 'tour.gif').validationError, isNotNull);
    expect(draft(bytes: 0).validationError, isNotNull);
    expect(draft(bytes: ApartmentVideo.maxBytes).validationError, isNull);
    expect(
        draft(bytes: ApartmentVideo.maxBytes + 1).validationError, isNotNull);
  });
  test(
      'replace/remove keep only one optional video without clearing photos or amenities',
      () {
    final first = draft();
    final replacement = draft(name: 'second.mov');
    final state =
        ApartmentAdvertState(apartmentVideo: first, amenities: ['Indoor Chef']);
    final replaced = state.copyWith(apartmentVideo: replacement);
    expect(replaced.apartmentVideo, same(replacement));
    final removed = replaced.copyWith(clearVideo: true);
    expect(removed.apartmentVideo, isNull);
    expect(removed.amenities, ['Indoor Chef']);
    expect(
        replaced
            .toCreateApartmentRequest()
            .copyWith(details: 'Updated')
            .apartmentVideo,
        same(replacement));
  });
  test('multipart adds exactly one video alongside images and manual address',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('stayverse-contract-');
    addTearDown(() => directory.delete(recursive: true));
    // Transport-only synthetic bytes; never sent to a server or native video decoder.
    final file =
        await File('${directory.path}/tour.mp4').writeAsBytes([1, 2, 3]);
    final video = ApartmentVideo(
        path: file.path,
        name: 'tour.mp4',
        bytes: 3,
        duration: const Duration(seconds: 42));
    final form = await buildApartmentFormData(CreateApartmentRequest(
        address: 'Synthetic test address',
        amenities: ['Indoor Chef', 'Elevator', 'Swimming Pool'],
        apartmentVideo: video,
        apartmentImages: [
          MultipartFile.fromBytes([1], filename: 'a.jpg'),
          MultipartFile.fromBytes([2], filename: 'b.jpg')
        ]));
    expect(form.files.where((x) => x.key == 'apartmentVideo').length, 1);
    expect(form.files.where((x) => x.key == 'apartmentImages').length, 2);
    expect(form.files.last.value.contentType.toString(), 'video/mp4');
    expect(Map.fromEntries(form.fields)['address'], 'Synthetic test address');
    final without = await buildApartmentFormData(
        CreateApartmentRequest(address: 'Synthetic address'));
    expect(without.files, isEmpty);
  });
}
