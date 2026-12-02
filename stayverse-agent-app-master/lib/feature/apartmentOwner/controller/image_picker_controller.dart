import 'dart:async';
import '../model/data/draft_photos.dart';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/data/enum/enums.dart';
import 'package:stayvers_agent/core/service/toast_service.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/image_picker_ui_state.dart';

import 'apartment_advert_notifier.dart';

final createApartmentPhotoBusy = StateProvider<bool>((ref) => false);

final createApartmentImagePicker =
    StateNotifierProvider<ImagePickerNotifier, List<ImageFile>>((ref) {
  return ImagePickerNotifier(ref, ProviderMode.create);
});

final editApartmentImagePicker =
    StateNotifierProvider<ImagePickerNotifier, List<ImageFile>>((ref) {
  return ImagePickerNotifier(ref, ProviderMode.edit);
});

final createImageSelectionValid = Provider<bool>((ref) {
  final images = ref.watch(createApartmentImagePicker);
  return images.length >= 2 && images.length <= 12;
});

final editImageSelectionValid = Provider<bool>((ref) {
  final images = ref.watch(editApartmentImagePicker);
  return images.length >= 2 && images.length <= 12;
});

class ImagePickerNotifier extends StateNotifier<List<ImageFile>> {
  ImagePickerNotifier(this.ref, this.mode) : super([]);

  final Ref ref;
  final ProviderMode mode;

  static const int minImages = 2;
  static const int maxImages = 12;

  final ImagePicker _picker = ImagePicker();

  final DraftPhotoStore _store = DraftPhotoStore();
  bool _picking = false;

  Future<void> pickImages() async {
    if (_picking || state.length >= maxImages) return;
    _picking = true;
    final busy = ref.read(createApartmentPhotoBusy.notifier);
    busy.state = true;
    final added = <ImageFile>[];
    String? warning;
    try {
      final picked = await _picker.pickMultiImage(
          maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
      for (final file in picked.take(maxImages - state.length)) {
        try {
          added.add(await _store.save(file));
        } on DraftPhotoException catch (error) {
          warning = error.message;
        }
      }
      if (!mounted) {
        for (final image in added) {
          await _store.remove(image);
        }
        return;
      }
      final updated = List<ImageFile>.unmodifiable([...state, ...added]);
      state = updated;
      final advert = mode == ProviderMode.create
          ? createApartmentAdvert
          : editApartmentAdvert;
      ref.read(advert.notifier).updateApartmentImages(updated);
      if (warning != null) BrimToast.showHint(warning);
    } catch (_) {
      if (mounted) {
        BrimToast.showError(
            'Unable to load these photos. Please select them again.');
      }
    } finally {
      _picking = false;
      if (busy.mounted) busy.state = false;
    }
  }

  void _release(ImageFile image) {
    unawaited(_store.remove(image).catchError((Object _) {}));
  }

  void removeImage(int index) {
    final removed = state[index];
    final updatedImages = List<ImageFile>.from(state)..removeAt(index);
    _release(removed);
    state = updatedImages;

    // Update apartment advert state
    final apartmentAdvert = mode == ProviderMode.create
        ? createApartmentAdvert
        : editApartmentAdvert;
    ref.read(apartmentAdvert.notifier).updateApartmentImages(updatedImages);
  }

  void setApartmentImages(List<ImageFile> images) {
    final limitedImages = List<ImageFile>.unmodifiable(images.take(maxImages));
    state = limitedImages;

    // Also update the apartment advert state
    final apartmentAdvert = mode == ProviderMode.create
        ? createApartmentAdvert
        : editApartmentAdvert;
    ref.read(apartmentAdvert.notifier).updateApartmentImages(limitedImages);
  }

  void clearImages() {
    for (final image in state) {
      _release(image);
    }
    setApartmentImages([]);
  }

  bool get isValid => state.length >= minImages && state.length <= maxImages;

  // Helper to check if we're at max capacity
  bool get isAtMaximum => state.length >= maxImages;
}

// pickImageProvider for cover and photo image picking

final createPickImageProvider =
    StateNotifierProvider<PickImageNotifier, Map<String, ImageFile?>>(
  (ref) => PickImageNotifier(mode: ProviderMode.create, ref: ref),
);

final editPickImageProvider =
    StateNotifierProvider<PickImageNotifier, Map<String, ImageFile?>>(
  (ref) => PickImageNotifier(mode: ProviderMode.edit, ref: ref),
);

class PickImageNotifier extends StateNotifier<Map<String, ImageFile?>> {
  final ProviderMode mode;
  final Ref ref;
  PickImageNotifier({required this.mode, required this.ref})
      : super({"profile": null, "cover": null, "featured": null});

  final ImagePicker _picker = ImagePicker();

  Future<void> pickProfilePicture() async {
    await _pickSingleImage("profile");
  }

  Future<void> pickCoverPhoto() async {
    await _pickSingleImage("cover");
  }

  Future<void> pickFeaturedImage() async {
    await _pickSingleImage("featured");
  }

  Future<void> _pickSingleImage(String type) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        final file = File(image.path);
        final bytes = await file.length();
        if (bytes <= 5 * 1024 * 1024) {
          state = {
            ...state,
            type: ImageFile(
              path: image.path,
              size: bytes,
              name: image.name,
            ),
          };
        } else {
          BrimToast.showHint('Image must be 5MB or smaller.');
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void removeImage(String type) {
    final newState = Map<String, ImageFile?>.from(state);
    newState[type] = null;
    state = newState;
  }

  // Add this method to reset all images
  void resetAllImages() {
    state = {"profile": null, "cover": null, "featured": null};
  }

  // For edit mode only
  void setInitialRemoteImage(String type, String? url) {
    if (url == null || url.isEmpty) return;
    if (mode != ProviderMode.edit) return; // only edit mode loads

    // Prevent overriding if already loaded
    if (state[type] != null) return;

    state = {
      ...state,
      type: ImageFile(
        path: url,
        size: 0,
        name: "remote_$type",
        isRemote: true,
      ),
    };
  }
}
