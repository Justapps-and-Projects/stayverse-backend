import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/data/enum/enums.dart';
import 'package:stayvers_agent/core/extension/extension.dart';
import 'package:stayvers_agent/core/extension/widget_extension.dart';
import 'package:stayvers_agent/shared/app_icons.dart';
import 'package:stayvers_agent/shared/buttons.dart';

import '../../../../core/config/constant.dart';
import '../../../../core/util/style/app_colors.dart';
import '../../controller/apartment_advert_notifier.dart';
import '../../controller/image_picker_controller.dart';
import '../ui_state/image_picker_ui_state.dart';

class ImagePickerWidget extends ConsumerWidget {
  final ProviderMode mode;
  const ImagePickerWidget({super.key, required this.mode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageProvider = mode == ProviderMode.create
        ? createApartmentImagePicker
        : editApartmentImagePicker;
    final apartmentAdvert = mode == ProviderMode.create
        ? createApartmentAdvert
        : editApartmentAdvert;

    final images = ref.watch(imageProvider);
    final notifier = ref.read(imageProvider.notifier);
    final apartmentState = ref.read(apartmentAdvert);
    final isValid = images.length >= 2 && images.length <= 12;
    final isAtMaximum = images.length >= 12;

    if (apartmentState.apartmentImages?.isNotEmpty == true && images.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(imageProvider.notifier).setApartmentImages(
              apartmentState.apartmentImages?.cast<ImageFile>() ?? [],
            );
      });
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: Text(
            'Upload Apartment Images',
            textAlign: TextAlign.start,
            style: $styles.text.h4.copyWith(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.w500,
              height: 0,
            ),
          ),
        ),
        Gap(10.spaceScale),
        if (images.isEmpty)
          Container(
            width: 218,
            height: 189,
            decoration: BoxDecoration(
              color: AppColors.black,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: AppColors.blue50),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                20.sbH,
                const Expanded(
                  child: AppIcon(
                    AppIcons.img_upload,
                    size: 41,
                  ),
                ),
                AppBtn(
                  onPressed: () => notifier.pickImages(),
                  semanticLabel: '',
                  borderRadius: 5,
                  expand: true,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: 'Click to upload image'.txt(
                    size: 9,
                    fontWeight: FontWeight.w400,
                    fontFamily: Constant.satoshi,
                    color: AppColors.black,
                  ),
                ).paddingSymmetric(horizontal: 10),
                10.sbH,
              ],
            ),
          )
        else
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: isAtMaximum ? images.length : images.length + 1,
              itemBuilder: (context, index) {
                if (index == images.length && !isAtMaximum) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 25.0),
                    child: Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: AppColors.black,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.blue50),
                      ),
                      child: InkWell(
                        onTap: () => notifier.pickImages(),
                        child: const Center(
                          child: AppIcon(
                            AppIcons.img_upload,
                            size: 41,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AppBtn(
                        onPressed: () => notifier.removeImage(index),
                        semanticLabel: '',
                        bgColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        child: const AppIcon(
                          AppIcons.cancel,
                          size: 26,
                          color: AppColors.grey8D,
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: images[index].isRemote
                              ? Image.network(
                                  images[index].path,
                                  fit: BoxFit.cover,
                                  width: 160,
                                )
                              : Image.file(
                                  images[index].localFile,
                                  fit: BoxFit.cover,
                                  width: 160,
                                  cacheWidth: 480,
                                  errorBuilder: (_, __, ___) => const Center(
                                      child: Text(
                                          'Photo unavailable. Please select it again.')),
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        4.sbH,
        'JPG, PNG or WebP photos (maximum 5 MB each)'.txt10(
          fontWeight: FontWeight.w500,
          color: AppColors.grey8D,
        ),
        if (!isValid)
          '**minimum of 2 images required**'.txt10(
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
      ],
    );
  }
}
