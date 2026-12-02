import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/data/enum/enums.dart';
import 'package:stayvers_agent/core/extension/extension.dart';
import 'package:stayvers_agent/core/extension/media_type_extension.dart';
import 'package:stayvers_agent/core/service/brimPlace/brim_place.dart';
import 'package:stayvers_agent/core/service/toast_service.dart';
import 'package:stayvers_agent/core/util/style/app_colors.dart';
import 'package:stayvers_agent/core/util/textField/app_text_field.dart';
import 'package:stayvers_agent/feature/apartmentOwner/controller/image_picker_controller.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/custom_textfield_ui_state.dart';
import 'package:stayvers_agent/feature/chefOwner/controller/chef_profile_controller.dart';
import 'package:stayvers_agent/feature/chefOwner/model/data/chef_profile_request.dart';
import 'package:stayvers_agent/feature/discover/model/data/confirmation_page_args.dart';
import 'package:stayvers_agent/feature/discover/view/component/confirmation_page.dart';
import 'package:stayvers_agent/shared/app_back_button.dart';
import 'package:stayvers_agent/shared/buttons.dart';
import 'package:stayvers_agent/shared/skeleton.dart';

import '../../../apartmentOwner/view/component/custom_textfield.dart';
import '../../controller/culinary_specialties_controller.dart';
import '../component/chef_location_input.dart';
import '../component/cover_image.dart';
import '../component/profile_image_widget.dart';
import 'culinary_specialties_page.dart';

class SetupProfilePage extends ConsumerStatefulWidget {
  static const route = '/SetupProfilePage';
  const SetupProfilePage({super.key});

  @override
  ConsumerState<SetupProfilePage> createState() => _SetupProfilePageState();
}

class _SetupProfilePageState extends ConsumerState<SetupProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();
  final TextEditingController _pricingController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final FocusNode _locationFocusNode = FocusNode();
  String? _selectedPlaceId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _fullNameController,
      _bioController,
      _aboutController,
      _pricingController,
      _locationController,
    ]) {
      controller.addListener(_onFormChanged);
    }
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  void _onLocationSelected(String? placeId, String address) {
    _locationController.text = address;
    setState(() => _selectedPlaceId = placeId);
  }

  double get _parsedPricing {
    final raw = _pricingController.text.trim().isNotEmpty
        ? _pricingController.text
        : ref.read(textFieldProvider('Menu & Pricing'));
    return double.tryParse(raw.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
  }

  List<String> get _missingRequirements {
    final missing = <String>[];
    if (_fullNameController.text.trim().isEmpty) {
      missing.add('full name');
    }
    if (_locationController.text.trim().isEmpty) {
      missing.add('location');
    }
    if (_bioController.text.trim().isEmpty) missing.add('bio');
    if (_aboutController.text.trim().isEmpty) missing.add('about');
    final selectedSpecialties = ref
        .read(createCulinarySpecialtiesProvider)
        .where((specialty) => specialty.isSelected)
        .length;
    if (selectedSpecialties < 3) {
      missing.add('at least 3 culinary specialties');
    }
    if (_parsedPricing <= 0) missing.add('hourly price');
    final imageState = ref.read(createPickImageProvider);
    if (imageState['profile'] == null) missing.add('profile picture');
    if (imageState['cover'] == null) missing.add('cover photo');
    return missing;
  }

  @override
  void dispose() {
    for (final controller in [
      _fullNameController,
      _bioController,
      _aboutController,
      _pricingController,
      _locationController,
    ]) {
      controller.removeListener(_onFormChanged);
      controller.dispose();
    }
    _locationFocusNode.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_isSubmitting) return false;
    return _missingRequirements.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(createCulinarySpecialtiesProvider);
    ref.watch(createPickImageProvider);
    ref.watch(textFieldProvider('Menu & Pricing'));

    return BrimSkeleton(
      isBusy: ref.watch(chefController).isBusy,
      appBar: AppBar(
        surfaceTintColor: AppColors.white,
        leading: const AppBackButton(),
      ),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 18),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              'Set up profile'.txt(
                size: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
              'Please fill in this form to create a profile'.txt14(
                fontWeight: FontWeight.w400,
                color: AppColors.black,
              ),
              23.sbH,
              AppTextField(
                title: 'Fullname',
                controller: _fullNameController,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Full name is required' : null,
              ),
              27.sbH,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Location',
                    style: $styles.text.h4.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                      height: 0,
                    ),
                  ),
                  10.sbH,
                  ChefLocationInput(
                    controller: _locationController,
                    focusNode: _locationFocusNode,
                    placeId: _selectedPlaceId,
                    onPlaceIdChanged: (placeId) {
                      setState(() => _selectedPlaceId = placeId);
                    },
                    onLocationSelected: _onLocationSelected,
                    onModeChanged: (_) => _onFormChanged(),
                  ),
                ],
              ),
              27.sbH,
              AppTextField(
                title: 'Bio',
                controller: _bioController,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
                minLines: 3,
                textInputType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                borderRadius: BorderRadius.circular(17),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Bio is required' : null,
              ),
              27.sbH,
              AppTextField(
                title: 'About',
                controller: _aboutController,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
                minLines: 3,
                textInputType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                borderRadius: BorderRadius.circular(17),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'About is required' : null,
              ),
              12.sbH,
              const CulinarySpecialtiesSelection(mode: ProviderMode.create),
              27.sbH,
              SizedBox(
                width: 160,
                child: CustomTextField(
                  semanticLabel: 'Menu & Pricing',
                  title: 'Menu & Pricing /hour',
                  controller: _pricingController,
                  inputFormatters: [MoneyFormatter()],
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _onFormChanged(),
                ),
              ),
              27.sbH,
              const ProfilePictureWidget(mode: ProviderMode.create),
              27.sbH,
              const CoverPhotoWidget(mode: ProviderMode.create),
              35.sbH,
              if (!_canSubmit && _missingRequirements.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Still needed: ${_missingRequirements.join(', ')}.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.grey8D,
                    ),
                  ),
                ),
              AppBtn.from(
                text: 'Submit',
                expand: true,
                textStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _canSubmit ? AppColors.white : AppColors.grey8D,
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                bgColor: _canSubmit ? AppColors.black : AppColors.greyF4,
                onPressed: _canSubmit ? () => _submit(context) : null,
              ),
              17.sbH,
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
    final selectedSpecialties = ref
        .read(createCulinarySpecialtiesProvider)
        .where((specialty) => specialty.isSelected)
        .toList();

    if (selectedSpecialties.length < 3) {
      BrimToast.showHint('Please select at least 3 culinary specialties.');
      return;
    }

    if (selectedSpecialties.length > 5) {
      BrimToast.showHint('Please select at most 5 culinary specialties.');
      return;
    }
    var placeId = (_selectedPlaceId ?? '').trim();
    final locationText = _locationController.text.trim();

    if (placeId.isEmpty && locationText.isNotEmpty) {
      final geocoded = await BrimPlace.geocodeAddress(locationText);
      placeId = geocoded?.placeId?.trim() ?? '';
      if (placeId.isEmpty) {
        BrimToast.showHint(
          'Could not find that location. Pick on the map or choose a suggestion.',
        );
        return;
      }
      setState(() => _selectedPlaceId = placeId);
    }

    if (placeId.isEmpty) {
      BrimToast.showHint('Please enter or pick your location.');
      return;
    }

    final imageState = ref.read(createPickImageProvider);
    final profileImage = imageState['profile'];
    final coverImage = imageState['cover'];

    if (profileImage == null || coverImage == null) {
      BrimToast.showHint('Please upload both a profile picture and cover photo.');
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      BrimToast.showHint('Please complete all required fields.');
      return;
    }

    _formKey.currentState!.save();

    final pricingStr =
        (_pricingController.text.trim().isNotEmpty
                ? _pricingController.text
                : ref.read(textFieldProvider('Menu & Pricing')))
            .replaceAll(RegExp(r'[^0-9.]'), '');
    final pricing = double.tryParse(pricingStr) ?? 0.0;
    if (pricing <= 0) {
      BrimToast.showHint('Please enter a valid hourly price.');
      return;
    }

    final specialtyNames =
        selectedSpecialties.map((specialty) => specialty.name).toList();

    final profileExt = profileImage.name.split('.').last;
    final profileContentType = getContentTypeFromExtension(profileExt);
    final profilePictureFiles = [
      await MultipartFile.fromFile(
        profileImage.path,
        filename: profileImage.name,
        contentType: profileContentType,
      ),
    ];

    final coverExt = coverImage.name.split('.').last;
    final coverContentType = getContentTypeFromExtension(coverExt);
    final coverPhotoFiles = [
      await MultipartFile.fromFile(
        coverImage.path,
        filename: coverImage.name,
        contentType: coverContentType,
      ),
    ];

    final request = ChefProfileRequest(
      fullName: _fullNameController.text.trim(),
      placeId: placeId,
      bio: _bioController.text.trim(),
      about: _aboutController.text.trim(),
      culinarySpecialties: specialtyNames,
      pricingPerHour: pricing,
      profilePicture: profilePictureFiles,
      coverPhoto: coverPhotoFiles,
    );

    final proceed =
        await ref.read(chefController.notifier).createChefProfile(request);

    if (!mounted) return;

    if (proceed) {
      _resetState();
      ref.read(chefController.notifier).getChefStatus();
      $navigate.toWithParameters(
        ConfirmationPage.route,
        args: ConfirmationPageArgs(
          message: 'Your chef profile is now live on Stayverse.',
          onContinue: () {
            $navigate.popUntil(2);
          },
        ),
      );
    }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _resetState() {
    ref.read(createPickImageProvider.notifier).removeImage('profile');
    ref.read(createPickImageProvider.notifier).removeImage('cover');
    ref.read(createCulinarySpecialtiesProvider.notifier).reset();
    for (final label in ['Menu & Pricing']) {
      ref.read(textFieldProvider(label).notifier).updateText('');
    }
  }
}
