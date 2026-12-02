import 'package:dio/dio.dart';

class ChefProfileRequest {
  final String? fullName;
  final String? placeId;
  final String? bio;
  final String? about;
  final List<String>? culinarySpecialties;
  final double? pricingPerHour;
  final List<MultipartFile>? profilePicture;
  final List<MultipartFile>? coverPhoto;

  ChefProfileRequest({
    this.fullName,
    this.placeId,
    this.bio,
    this.about,
    this.culinarySpecialties,
    this.pricingPerHour,
    this.profilePicture,
    this.coverPhoto,
  });

  ChefProfileRequest copyWith({
    String? fullName,
    String? placeId,
    String? bio,
    String? about,
    List<String>? culinarySpecialties,
    double? pricingPerHour,
    List<MultipartFile>? profilePicture,
    List<MultipartFile>? coverPhoto,
  }) =>
      ChefProfileRequest(
        fullName: fullName ?? this.fullName,
        placeId: placeId ?? this.placeId,
        bio: bio ?? this.bio,
        about: about ?? this.about,
        culinarySpecialties: culinarySpecialties ?? this.culinarySpecialties,
        pricingPerHour: pricingPerHour ?? this.pricingPerHour,
        profilePicture: profilePicture ?? this.profilePicture,
        coverPhoto: coverPhoto ?? this.coverPhoto,
      );

}
Future<FormData> buildChefProfileFormData(ChefProfileRequest request) async {
  final formData = FormData();

  void addField(String key, dynamic value) {
    if (value == null) return;
    final text = value.toString().trim();
    if (text.isEmpty) return;
    formData.fields.add(MapEntry(key, text));
  }

  addField('fullName', request.fullName);
  addField('placeId', request.placeId);
  addField('bio', request.bio);
  addField('about', request.about);
  addField('pricingPerHour', request.pricingPerHour);

  for (final specialty in request.culinarySpecialties ?? const <String>[]) {
    formData.fields.add(MapEntry('culinarySpecialties', specialty));
  }

  for (final file in request.profilePicture ?? const <MultipartFile>[]) {
    formData.files.add(MapEntry('profilePicture', file));
  }

  for (final file in request.coverPhoto ?? const <MultipartFile>[]) {
    formData.files.add(MapEntry('coverPhoto', file));
  }

  return formData;
}