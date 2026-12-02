import 'package:dio/dio.dart';
import 'package:stayvers_agent/core/config/dependecies.dart';
import 'package:stayvers_agent/core/data/server_respond.dart';
import 'package:stayvers_agent/core/data/typedefs.dart';
import 'package:stayvers_agent/core/util/app/logger.dart';
import 'package:stayvers_agent/feature/apartmentOwner/model/data/create_apartment_request.dart';

class _ApartmentPath {
  static String createapartment = "/apartment";
  static String updateApartment(String apartmentId) =>
      "/apartment/$apartmentId";
}

class ApartmentNetworkRespository {
  final log = BrimLogger.load("ApartmentRepository");

  ApartmentNetworkRespository({required this.dio});

  final Dio dio;

  Future<ServerResponse?> createApartment(
      CreateApartmentRequest request) async {
    syncDioBaseUrl(dio);
    final formData = await buildApartmentFormData(request);

    final result = await dio.post<DynamicMap>(
      _ApartmentPath.createapartment,
      data: formData,
    );

    return result.data == null ? null : ServerResponse.fromJson(result.data!);
  }

  Future<ServerResponse?> updateApartment(
      String apartmentId, CreateApartmentRequest request) async {
    syncDioBaseUrl(dio);
    final formData = await buildApartmentFormData(request);

    final result = await dio.put<DynamicMap>(
      _ApartmentPath.updateApartment(apartmentId),
      data: formData,
    );

    return result.data == null ? null : ServerResponse.fromJson(result.data!);
  }
}
