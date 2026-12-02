import '../component/apartment_video_picker.dart';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/extension/extension.dart';
import 'package:stayvers_agent/core/extension/media_type_extension.dart';
import 'package:stayvers_agent/core/service/date_time_service.dart';
import 'package:stayvers_agent/core/service/toast_service.dart';
import 'package:stayvers_agent/core/util/style/app_colors.dart';
import 'package:stayvers_agent/feature/apartmentOwner/controller/preview_amenities_controller.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/image_picker_ui_state.dart';
import 'package:stayvers_agent/feature/dashboard/view/page/dashboard_page.dart';
import 'package:stayvers_agent/feature/discover/view/component/confirmation_page.dart';
import 'package:stayvers_agent/shared/app_back_button.dart';
import 'package:stayvers_agent/shared/app_icons.dart';
import 'package:stayvers_agent/shared/buttons.dart';
import 'package:stayvers_agent/shared/skeleton.dart';

import '../../../discover/model/data/confirmation_page_args.dart';
import '../../controller/apartment_advert_notifier.dart';
import '../../controller/create_apartment_controller.dart';
import '../component/apartment_info_container.dart';
import '../component/preview_amenity_widget.dart';

class NewAdvertPreviewPage extends ConsumerStatefulWidget {
  static const route = '/NewAdvertPreviewPage';
  const NewAdvertPreviewPage({super.key});

  @override
  ConsumerState<NewAdvertPreviewPage> createState() =>
      _NewAdvertPreviewPageState();
}

class _NewAdvertPreviewPageState extends ConsumerState<NewAdvertPreviewPage> {
  final PageController _pageController = PageController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Ensure we're using the latest data from the controllers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(createApartmentAdvert.notifier).updateStateFromControllers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final allAmenities = ref.watch(amenityProvider);
    final formData = ref.watch(createApartmentAdvert);
    final formattedPrice = formData.pricePerDay != null &&
            formData.pricePerDay! > 0
        ? 'N${formData.pricePerDay!.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}k'
        : 'N/A';

    return BrimSkeleton(
      isBusy: _isSubmitting || ref.watch(apartmentController).isBusy,
      appBar: AppBar(
        leading: const AppBackButton(),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        title: 'Preview'.txt20(
          fontWeight: FontWeight.w500,
          color: AppColors.black,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: formData.apartmentImages?.length ?? 0,
                    itemBuilder: (context, index) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: formData.apartmentImages != null &&
                                File(formData.apartmentImages![index].path)
                                    .existsSync()
                            ? Image.file(
                                File(formData.apartmentImages![index].path),
                                fit: BoxFit.cover,
                                width: 160,
                              )
                            : const Center(
                                child: Text(
                                  'Image not found',
                                  style: TextStyle(
                                      color: AppColors.black0C, fontSize: 12),
                                ),
                              ),
                      );
                    },
                  ),
                  Positioned(
                    bottom: 13,
                    child: SmoothPageIndicator(
                      controller: _pageController,
                      count: formData.apartmentImages?.length ?? 0,
                      effect: WormEffect(
                        dotHeight: 6,
                        dotWidth: 6,
                        activeDotColor: AppColors.white,
                        dotColor: AppColors.white.withValues(alpha: 0.70),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            12.sbH,
            if (formData.apartmentVideo != null)
              ApartmentVideoPreview(
                  key: ValueKey(formData.apartmentVideo!.path),
                  video: formData.apartmentVideo!),
            (formData.apartmentName?.isNotEmpty == true
                    ? formData.apartmentName
                    : 'N/A')!
                .txt20(
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
            8.sbH,
            Row(
              children: [
                formattedPrice.txt16(
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
                '/night'.txt14(
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey8D,
                ),
              ],
            ),
            22.sbH,
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                  border: Border.symmetric(
                      horizontal: BorderSide(color: AppColors.greyF7))),
              padding: const EdgeInsets.symmetric(vertical: 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  'Apartment Details'.txt16(
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                  10.sbH,
                  (formData.details?.isNotEmpty == true
                          ? formData.details
                          : 'N/A')!
                      .txt14(
                    fontWeight: FontWeight.w400,
                    color: AppColors.grey8D,
                  ),
                  14.sbH,
                  Wrap(
                    spacing: 16.0, // Add space between items
                    runSpacing: 16.0, // Add space between lines
                    children: [
                      if (formData.apartmentType?.isNotEmpty == true)
                        ApartmentDetailInfoContainer(
                          infoIcon: AppIcons.bedroom,
                          info: formData.apartmentType ?? '',
                        ),
                      if (formData.numberOfBathrooms != null &&
                          formData.numberOfBathrooms! > 0)
                        ApartmentDetailInfoContainer(
                            infoIcon: AppIcons.bathroom,
                            info:
                                '${formData.numberOfBathrooms} Bathroom${formData.numberOfBathrooms! > 1 ? 's' : ''}'),
                      if (formData.maxGuests != null && formData.maxGuests! > 0)
                        ApartmentDetailInfoContainer(
                          infoIcon: AppIcons.guest,
                          info:
                              '${formData.maxGuests} Guest${formData.maxGuests! > 1 ? 's' : ''}',
                        ),
                    ],
                  )
                ],
              ),
            ),
            16.sbH,
            AmenitiesWidget(
              amenityNames: formData.amenities ?? [],
              availableFeatures: allAmenities,
            ),
            15.sbH,
            const Divider(
              color: AppColors.greyF7,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: 'Location'.txt16(
                fontWeight: FontWeight.w500,
                color: AppColors.black,
              ),
              subtitle: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.grey8D,
                    size: 18,
                  ),
                  (formData.location?.isNotEmpty == true
                          ? formData.location
                          : 'N/A')!
                      .txt14(
                    fontWeight: FontWeight.w400,
                    color: AppColors.black,
                  ),
                ],
              ),
            ),
            23.sbH,
            const Divider(
              color: AppColors.greyF7,
            ),
            'House Rules'.txt16(
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
            10.sbH,
            (formData.houseRules?.isNotEmpty == true
                    ? formData.houseRules
                    : 'N/A')!
                .txt14(
              fontWeight: FontWeight.w400,
              color: AppColors.black,
            ),
            23.sbH,
            const Divider(
              color: AppColors.greyF7,
            ),
            'Time'.txt16(
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
            10.sbH,
            (formData.checkIn?.isNotEmpty == true
                    ? 'Check-in: ${DateTimeService.formatTime(formData.checkIn)}'
                    : 'N/A')
                .txt14(
              fontWeight: FontWeight.w500,
              color: AppColors.grey8D,
            ),
            (formData.checkOut?.isNotEmpty == true
                    ? 'Check-out: ${DateTimeService.formatTime(formData.checkOut)}'
                    : 'N/A')
                .txt14(
              fontWeight: FontWeight.w500,
              color: AppColors.grey8D,
            ),
            53.sbH,
            AppBtn.from(
              text: 'Post',
              expand: true,
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
              bgColor: AppColors.black,
              onPressed: _isSubmitting ? null : _submit,
            ),
            17.sbH,
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    ref.read(createApartmentAdvert.notifier).updateStateFromControllers();
    final formData = ref.read(createApartmentAdvert);

    if ((formData.location ?? '').trim().isEmpty) {
      BrimToast.showHint('Please enter an apartment location.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final request = formData.toCreateApartmentRequest();
      final processedImages = <MultipartFile>[];

      for (final image in formData.apartmentImages ?? <ImageFile>[]) {
        final imageFile = File(image.path);
        if (!imageFile.existsSync()) continue;

        final extension = image.name.split('.').last.toLowerCase();
        processedImages.add(
          await MultipartFile.fromFile(
            image.path,
            filename: image.name,
            contentType: getContentTypeFromExtension(extension),
          ),
        );
      }

      if (processedImages.length < 2) {
        BrimToast.showHint('Please add at least two valid apartment images.');
        return;
      }

      final proceed = await ref
          .read(apartmentController.notifier)
          .createApartment(request.copyWith(apartmentImages: processedImages));
      if (!proceed || !mounted) return;

      ref.read(createApartmentAdvert.notifier).resetAllFormData(ref);
      $navigate.toWithParameters(
        ConfirmationPage.route,
        args: ConfirmationPageArgs(
          message:
              'Your apartment listing has been submitted for admin approval.',
          onContinue: () => $navigate.clearAllTo(DashBoardPage.route),
        ),
      );
    } catch (_) {
      BrimToast.showError(
        'Unable to post this apartment. Please check your connection and try again.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
