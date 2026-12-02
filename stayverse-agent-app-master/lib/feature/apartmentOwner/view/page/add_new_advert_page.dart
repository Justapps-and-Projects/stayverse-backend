import '../component/apartment_video_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/data/dropdown_data.dart';
import 'package:stayvers_agent/core/data/enum/enums.dart';
import 'package:stayvers_agent/core/extension/extension.dart';
import 'package:stayvers_agent/core/service/toast_service.dart';
import 'package:stayvers_agent/core/util/dropdown/app_dropdown.dart';
import 'package:stayvers_agent/core/util/style/app_colors.dart';
import 'package:stayvers_agent/core/util/textField/app_text_field.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/component/custom_textfield.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/time_picker_ui_state.dart';
import 'package:stayvers_agent/shared/buttons.dart';
import 'package:stayvers_agent/shared/skeleton.dart';

import '../../controller/amenity_selection_controller.dart';
import '../../controller/apartment_advert_notifier.dart';
import '../../controller/image_picker_controller.dart';
import '../component/advert_apartment_location_field.dart';
import '../component/image_picker_widget.dart';
import '../component/time_picker_widget.dart';
import 'amenitites_selection_page.dart';
import 'new_advert_preview_page.dart';

class ApartmentAdvert extends ConsumerWidget {
  const ApartmentAdvert({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apartmentTypeState = ref.watch(createApartmentType);
    final notifier = ref.read(createApartmentAdvert.notifier);
    return BrimSkeleton(
      isBusy: ref.watch(createApartmentVideoBusy) ||
          ref.watch(createApartmentPhotoBusy),
      appBar: AppBar(
        surfaceTintColor: AppColors.white,
      ),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 18),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            'New Advert'.txt(
              size: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
            'Please fill in this form to make a post'.txt14(
              fontWeight: FontWeight.w400,
              color: AppColors.black,
            ),
            23.sbH,
            AppTextField(
              title: 'Apartment Name',
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
              controller: notifier.apartmentNameController,
            ),
            27.sbH,
            AppTextField(
              title: 'Apartment Description',
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
              minLines: 3,
              borderRadius: BorderRadius.circular(17),
              controller: notifier.detailsController,
            ),
            27.sbH,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Location',
                  style: $styles.text.h4.copyWith(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    height: 0,
                  ),
                ),
                10.sbH,
                const ApartmentAdvertLocationSearch(
                  mode: ProviderMode.create,
                ),
              ],
            ),
            27.sbH,
            AppDropdown(
              title: 'Apartment Type',
              value: apartmentTypeState.selectedType,
              items: DropdownLists.apartmentTypes,
              onChanged: (selectedType) {
                ref
                    .read(createApartmentType.notifier)
                    .selectType(selectedType!);
                ref
                    .read(createApartmentAdvert.notifier)
                    .updateApartmentType(selectedType);
              },
            ),
            27.sbH,
            SizedBox(
              width: 160,
              child: CustomTextField(
                semanticLabel: 'No. Bedrooms',
                title: 'No. of bedrooms',
                keyboardType: TextInputType.number,
                controller: notifier.numberOfBathroomsController,
              ),
            ),
            27.sbH,
            const ImagePickerWidget(
              mode: ProviderMode.create,
            ),
            27.sbH,
            const ApartmentVideoPicker(),
            27.sbH,
            const AmenitiesSelection(
              mode: ProviderMode.create,
            ),
            27.sbH,
            Align(
              alignment: Alignment.topLeft,
              child: Text('Pricing (N/per night)',
                  textAlign: TextAlign.start,
                  style: $styles.text.h4.copyWith(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    height: 0,
                  )),
            ),
            Gap(10.spaceScale),
            SizedBox(
              width: 160,
              child: CustomTextField(
                  semanticLabel: 'Min. Price',
                  title: 'Min. Price',
                  titleColor: AppColors.grey8D,
                  inputFormatters: [MoneyFormatter()],
                  keyboardType: TextInputType.number,
                  controller: notifier.priceController),
            ),
            27.sbH,
            Align(
              alignment: Alignment.topLeft,
              child: Text('Cautioning Fee (Damages)',
                  textAlign: TextAlign.start,
                  style: $styles.text.h4.copyWith(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    height: 0,
                  )),
            ),
            Gap(10.spaceScale),
            SizedBox(
              width: 160,
              child: CustomTextField(
                semanticLabel: 'Caution Fee',
                title: 'Caution Fee',
                titleColor: AppColors.grey8D,
                inputFormatters: [MoneyFormatter()],
                keyboardType: TextInputType.number,
                controller: notifier.cautionFeeController,
              ),
            ),
            27.sbH,
            AppTextField(
              title: 'House Rules',
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
              minLines: 3,
              textInputType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              borderRadius: BorderRadius.circular(17),
              controller: notifier.houseRulesController,
            ),
            27.sbH,
            SizedBox(
              width: 160,
              child: CustomTextField(
                semanticLabel: 'No. Guest',
                title: 'No. of Guest (optional)',
                keyboardType: TextInputType.number,
                controller: notifier.maxGuestsController,
              ),
            ),
            27.sbH,
            const TimePickerWidget(
              mode: ProviderMode.create,
            ),
            37.sbH,
            AppBtn.from(
              text: 'Preview',
              expand: true,
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
              bgColor: AppColors.black,
              onPressed: () {
                _submit(ref);
              },
            ),
            17.sbH,
          ],
        ),
      ),
    );
  }
}

void _submit(WidgetRef ref) {
  if (ref.read(createApartmentVideoBusy) ||
      ref.read(createApartmentPhotoBusy)) {
    BrimToast.showHint(
        'Please wait until the selected media has been checked.');
    return;
  }
  final notifier = ref.read(createApartmentAdvert.notifier);
  final timeState = ref.read(createApartmentTimePicker);
  final selectedAmenities = ref
      .read(createApartmentAmenities)
      .where((amenity) => amenity.isSelected)
      .toList();
  final selectedImages = ref.read(createApartmentImagePicker);
  final isAmenitiesValid = selectedAmenities.length >= 3;
  final isImagesValid = selectedImages.length >= 2;

  final apartmentName = notifier.apartmentNameController.text.trim();
  final details = notifier.detailsController.text.trim();
  final location = notifier.locationController.text.trim();
  final bedrooms = int.tryParse(notifier.numberOfBathroomsController.text);
  final price = double.tryParse(
    notifier.priceController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
  );
  final checkInTime = timeState.checkInTime;
  final checkOutTime = timeState.checkOutTime;

  if (apartmentName.isEmpty || details.isEmpty || location.isEmpty) {
    BrimToast.showHint(
        'Please add the apartment name, description, and location.');
    return;
  }

  if (bedrooms == null || bedrooms < 0 || price == null || price <= 0) {
    BrimToast.showHint('Please enter a valid number of bedrooms and price.');
    return;
  }

  // Image & amenities validation
  if (!isAmenitiesValid || !isImagesValid) {
    BrimToast.showHint(
        'Please select at least 3 amenities and upload at least 2 images.');
    return;
  }

  // Time validation
  if (checkInTime == null || checkOutTime == null) {
    BrimToast.showHint('Please add a check-in and check-out time.');
    return;
  }

  notifier.updateStateFromControllers();
  notifier.updateApartmentImages(List.unmodifiable(selectedImages));
  notifier.updateAmenities(
      List.unmodifiable(selectedAmenities.map((item) => item.name)));
  $navigate.toWithParameters(NewAdvertPreviewPage.route,
      args: ref.read(createApartmentAdvert));
}
