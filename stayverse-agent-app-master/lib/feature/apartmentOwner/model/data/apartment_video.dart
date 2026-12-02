import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

class ApartmentVideo {
  const ApartmentVideo(
      {required this.path,
      required this.name,
      required this.bytes,
      required this.duration});
  static const maxDuration = Duration(seconds: 42);
  static const maxBytes = 50 * 1024 * 1024;
  final String path;
  final String name;
  final int bytes;
  final Duration duration;
  String get extension => name.split('.').last.toLowerCase();

  String? get validationError {
    if (!['mp4', 'mov'].contains(extension)) {
      return 'Choose an MP4 or MOV video.';
    }
    if (bytes <= 0 || bytes > maxBytes) {
      return 'Video must be no larger than 50 MB.';
    }
    if (duration <= Duration.zero || duration > maxDuration) {
      return 'Choose a video lasting no more than 42 seconds.';
    }
    return null;
  }

  Future<MultipartFile> toMultipartFile() async {
    final error = validationError;
    if (error != null) {
      throw ArgumentError(error);
    }
    final size = await File(path).length();
    if (size <= 0 || size > maxBytes) {
      throw ArgumentError('Video must be no larger than 50 MB.');
    }
    return MultipartFile.fromFile(path,
        filename: name,
        contentType:
            MediaType('video', extension == 'mov' ? 'quicktime' : 'mp4'));
  }
}
