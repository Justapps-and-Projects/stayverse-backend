import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/config/constant.dart';
import 'package:stayvers_agent/core/extension/extension.dart';
import 'package:stayvers_agent/core/service/brimPlace/brim_place.dart';
import 'package:stayvers_agent/core/service/location/location_service.dart';
import 'package:stayvers_agent/core/service/toast_service.dart';
import 'package:stayvers_agent/core/util/map/map_utility.dart';
import 'package:stayvers_agent/core/util/style/app_colors.dart';
import 'package:stayvers_agent/shared/app_back_button.dart';
import 'package:stayvers_agent/shared/buttons.dart';

class ChefMapLocationResult {
  final String placeId;
  final String address;

  const ChefMapLocationResult({
    required this.placeId,
    required this.address,
  });
}

class ChefMapLocationPicker extends StatefulWidget {
  final LatLng? initialPosition;

  const ChefMapLocationPicker({
    super.key,
    this.initialPosition,
  });

  static Future<ChefMapLocationResult?> show(
    BuildContext context, {
    LatLng? initialPosition,
  }) {
    return Navigator.of(context).push<ChefMapLocationResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ChefMapLocationPicker(initialPosition: initialPosition),
      ),
    );
  }

  @override
  State<ChefMapLocationPicker> createState() => _ChefMapLocationPickerState();
}

class _ChefMapLocationPickerState extends State<ChefMapLocationPicker> {
  GoogleMapController? _mapController;
  LatLng _selectedPosition = Constant.defaultLocation;
  String _addressPreview = 'Move the map to pick a location';
  bool _isResolving = false;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _selectedPosition = widget.initialPosition ?? Constant.defaultLocation;
    _resolveAddress(_selectedPosition);
    _centerOnUserLocation();
  }

  Future<void> _centerOnUserLocation() async {
    final position = await LocationService.currentLocation();
    if (!mounted || position == null) return;

    setState(() => _selectedPosition = position);
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 16),
      ),
    );
    await _resolveAddress(position);
  }

  Future<void> _resolveAddress(LatLng position) async {
    setState(() => _isResolving = true);
    final response = await BrimPlace.getAddress(position);
    if (!mounted) return;

    final address = response?.results?.isNotEmpty == true
        ? response!.results!.first.formattedAddress
        : null;

    setState(() {
      _isResolving = false;
      _addressPreview = address ?? 'Move the map to pick a location';
    });
  }

  Future<void> _confirmLocation() async {
    if (_isConfirming) return;

    setState(() => _isConfirming = true);
    final response = await BrimPlace.getAddress(_selectedPosition);
    if (!mounted) return;

    final result = response?.results?.isNotEmpty == true
        ? response!.results!.first
        : null;
    final placeId = result?.placeId?.trim() ?? '';
    final address = result?.formattedAddress?.trim() ?? '';

    setState(() => _isConfirming = false);

    if (placeId.isEmpty || address.isEmpty) {
      BrimToast.showHint('Could not resolve this location. Try another spot.');
      return;
    }

    Navigator.of(context).pop(
      ChefMapLocationResult(placeId: placeId, address: address),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: AppColors.white,
        leading: const AppBackButton(),
        title: const Text('Pick location on map'),
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (controller) {
              _mapController = controller;
              controller.animateCamera(
                CameraUpdate.newCameraPosition(
                  CameraPosition(target: _selectedPosition, zoom: 16),
                ),
              );
            },
            style: MapUtility.instance.mapStyle,
            myLocationButtonEnabled: false,
            compassEnabled: true,
            mapToolbarEnabled: false,
            myLocationEnabled: true,
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: _selectedPosition,
              zoom: 16,
            ),
            onCameraMove: (position) {
              _selectedPosition = position.target;
            },
            onCameraIdle: () => _resolveAddress(_selectedPosition),
          ),
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 36),
              child: Icon(
                Icons.location_on,
                size: 42,
                color: AppColors.black,
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              elevation: 2,
              child: IconButton(
                tooltip: 'My location',
                onPressed: _centerOnUserLocation,
                icon: const Icon(Icons.my_location),
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _isResolving
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Text(
                          _addressPreview,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                        ),
                ),
                12.sbH,
                AppBtn.from(
                  text: _isConfirming ? 'Confirming...' : 'Confirm location',
                  expand: true,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  bgColor: AppColors.black,
                  onPressed: _isConfirming ? null : _confirmLocation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
