import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../view/ui_state/image_picker_ui_state.dart';

class DraftPhotoException implements Exception {
  const DraftPhotoException(this.message);
  final String message;
}

class DraftPhotoStore {
  DraftPhotoStore({Future<Directory> Function()? directory})
      : _directory = directory ?? getApplicationSupportDirectory;
  final Future<Directory> Function() _directory;
  static const formats = ['jpg', 'jpeg', 'png', 'webp'];
  static const maxBytes = 5 * 1024 * 1024;

  Future<Directory> _folder() async =>
      Directory('${(await _directory()).path}/apartment-photo-drafts')
          .create(recursive: true);

  Future<ImageFile> save(XFile source) async {
    final extension = source.name.split('.').last.toLowerCase();
    if (!formats.contains(extension)) {
      throw const DraftPhotoException('Choose JPG, PNG or WebP photos.');
    }
    final size = await source.length();
    if (size <= 0 || size > maxBytes) {
      throw const DraftPhotoException(
          'Each photo must be no larger than 5 MB.');
    }
    final path = '${(await _folder()).path}/${const Uuid().v4()}.$extension';
    await source.saveTo(path);
    return ImageFile(
        path: path, size: size, name: source.name, isManagedCopy: true);
  }

  Future<void> remove(ImageFile image) async {
    if (!image.isManagedCopy || image.isRemote) return;
    final file = image.localFile;
    final folder = await _folder();
    // Never delete the original gallery file or arbitrary caller-supplied paths.
    if (file.parent.absolute.path != folder.absolute.path) return;
    if (await file.exists()) await file.delete();
  }
}

Future<List<MultipartFile>> prepareApartmentPhotos(
    List<ImageFile> images) async {
  if (images.length < 2 || images.length > 12) {
    throw const DraftPhotoException(
        'Please add between 2 and 12 apartment photos.');
  }
  final files = <MultipartFile>[];
  for (final image in images) {
    if (image.isRemote || !await image.localFile.exists()) {
      throw const DraftPhotoException(
          'A selected photo is unavailable. Go back and select your photos again.');
    }
    final extension = image.name.split('.').last.toLowerCase();
    final bytes = await image.localFile.length();
    if (!DraftPhotoStore.formats.contains(extension) ||
        bytes <= 0 ||
        bytes > DraftPhotoStore.maxBytes) {
      throw const DraftPhotoException(
          'Use JPG, PNG or WebP photos no larger than 5 MB.');
    }
    files.add(await MultipartFile.fromFile(image.localFile.path,
        filename: image.name,
        contentType:
            MediaType('image', extension == 'jpg' ? 'jpeg' : extension)));
  }
  return files;
}
