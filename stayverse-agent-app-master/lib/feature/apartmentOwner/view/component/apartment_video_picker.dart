import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../controller/apartment_advert_notifier.dart';
import '../../model/data/apartment_video.dart';

class ApartmentVideoPicker extends ConsumerStatefulWidget {
  const ApartmentVideoPicker({super.key, this.chooseVideo});
  final Future<XFile?> Function()? chooseVideo;
  @override
  ConsumerState<ApartmentVideoPicker> createState() =>
      _ApartmentVideoPickerState();
}

class _ApartmentVideoPickerState extends ConsumerState<ApartmentVideoPicker> {
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    if (_busy) return;
    final busyController = ref.read(createApartmentVideoBusy.notifier);
    busyController.state = true;
    setState(() {
      _busy = true;
      _error = null;
    });
    VideoPlayerController? probe;
    try {
      final file = await (widget.chooseVideo ??
          () => ImagePicker().pickVideo(source: ImageSource.gallery))();
      if (file == null) return;
      final bytes = await File(file.path).length();
      final extension = file.name.split('.').last.toLowerCase();
      if (!['mp4', 'mov'].contains(extension)) {
        throw ArgumentError('Choose an MP4 or MOV video.');
      }
      if (bytes <= 0 || bytes > ApartmentVideo.maxBytes) {
        throw ArgumentError('Video must be no larger than 50 MB.');
      }
      probe = VideoPlayerController.file(File(file.path));
      await probe.initialize().timeout(const Duration(seconds: 15));
      if (probe.value.size.width <= 0 || probe.value.size.height <= 0) {
        throw ArgumentError('Choose a valid video with a picture.');
      }
      final video = ApartmentVideo(
          path: file.path,
          name: file.name,
          bytes: bytes,
          duration: probe.value.duration);
      final error = video.validationError;
      if (error != null) throw ArgumentError(error);
      if (!mounted) return;
      ref.read(createApartmentAdvert.notifier).setApartmentVideo(video);
    } on ArgumentError catch (error) {
      if (mounted) setState(() => _error = error.message.toString());
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Unable to open this video. Please choose another MP4 or MOV.');
      }
    } finally {
      try {
        if (probe != null) {
          await probe.dispose().timeout(const Duration(seconds: 2));
        }
      } catch (_) {
        // A failed native cleanup must not leave the form blocked.
      } finally {
        if (busyController.mounted) busyController.state = false;
        if (mounted) setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = ref.watch(createApartmentAdvert).apartmentVideo;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Apartment video (optional)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      const Text('One MP4 or MOV • Up to 42 seconds • Maximum 50 MB',
          style: TextStyle(color: Colors.black54, fontSize: 12)),
      const SizedBox(height: 12),
      if (video != null)
        ApartmentVideoPreview(key: ValueKey(video.path), video: video),
      Row(children: [
        Expanded(
            child: OutlinedButton.icon(
          onPressed: _busy ? null : _pick,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.video_library_outlined),
          label: Text(_busy
              ? 'Checking video…'
              : video == null
                  ? 'Add video'
                  : 'Replace video'),
          style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
        )),
        if (video != null)
          IconButton(
              tooltip: 'Remove video',
              onPressed: _busy
                  ? null
                  : () {
                      ref
                          .read(createApartmentAdvert.notifier)
                          .setApartmentVideo(null);
                      setState(() => _error = null);
                    },
              icon: const Icon(Icons.delete_outline)),
      ]),
      if (_error != null)
        Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error))),
    ]);
  }
}

class ApartmentVideoPreview extends StatefulWidget {
  const ApartmentVideoPreview({super.key, required this.video});
  final ApartmentVideo video;
  @override
  State<ApartmentVideoPreview> createState() => _ApartmentVideoPreviewState();
}

class _ApartmentVideoPreviewState extends State<ApartmentVideoPreview>
    with WidgetsBindingObserver {
  late final VideoPlayerController _controller;
  bool _failed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = VideoPlayerController.file(File(widget.video.path));
    _initialize();
  }

  void _pause() {
    if (_controller.value.isInitialized) {
      unawaited(_controller.pause().catchError((Object _) {}));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) _pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  Future<void> _initialize() async {
    try {
      await _controller.initialize().timeout(const Duration(seconds: 15));
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.dispose().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (_controller.value.isInitialized && !_failed)
            ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: Stack(alignment: Alignment.center, children: [
                    VideoPlayer(_controller),
                    IconButton.filled(
                      tooltip: _controller.value.isPlaying
                          ? 'Pause video'
                          : 'Play video',
                      icon: Icon(_controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow),
                      onPressed: () async {
                        try {
                          if (_controller.value.isPlaying) {
                            await _controller.pause();
                          } else {
                            if (_controller.value.position >=
                                _controller.value.duration) {
                              await _controller.seekTo(Duration.zero);
                            }
                            await _controller.play();
                          }
                        } catch (_) {
                          if (mounted) setState(() => _failed = true);
                        }
                        if (mounted) setState(() {});
                      },
                    ),
                  ]),
                )),
          if (!_controller.value.isInitialized && !_failed)
            const SizedBox(
                height: 100, child: Center(child: CircularProgressIndicator())),
          if (_failed)
            const Text(
                'Video preview unavailable. Remove it and choose another video.'),
          const SizedBox(height: 8),
          Text(widget.video.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
              '${(widget.video.duration.inMilliseconds / 1000).toStringAsFixed(1)} seconds • ${(widget.video.bytes / (1024 * 1024)).toStringAsFixed(1)} MB',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      );
}
