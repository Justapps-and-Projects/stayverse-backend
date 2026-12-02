import 'dart:io';

class ImageFile {
  final String path;
  final int size;
  final String name;
  final bool isRemote;
  final bool isManagedCopy;
  ImageFile(
      {required this.path,
      required this.size,
      required this.name,
      this.isRemote = false,
      this.isManagedCopy = false});
  File get localFile =>
      path.startsWith('file:') ? File.fromUri(Uri.parse(path)) : File(path);
}
