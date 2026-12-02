import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/extension/extension.dart';
import 'package:stayvers_agent/core/util/app/helper.dart';
import 'package:stayvers_agent/core/util/style/app_colors.dart';
import 'package:stayvers_agent/feature/chefOwner/view/component/chef_location_search.dart';
import 'package:stayvers_agent/feature/chefOwner/view/component/chef_map_location_picker.dart';
import 'package:stayvers_agent/shared/buttons.dart';

enum ChefLocationInputMode { search, map }

class ChefLocationInput extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? placeId;
  final ValueChanged<String?> onPlaceIdChanged;
  final void Function(String? placeId, String address)? onLocationSelected;
  final ValueChanged<ChefLocationInputMode> onModeChanged;

  const ChefLocationInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.placeId,
    required this.onPlaceIdChanged,
    this.onLocationSelected,
    required this.onModeChanged,
  });

  @override
  State<ChefLocationInput> createState() => _ChefLocationInputState();
}

class _ChefLocationInputState extends State<ChefLocationInput> {
  ChefLocationInputMode _mode = ChefLocationInputMode.search;

  void _setMode(ChefLocationInputMode mode) {
    if (_mode == mode) return;
    setState(() => _mode = mode);
    widget.onModeChanged(mode);
  }

  Future<void> _openMapPicker() async {
    closKeyPad(context);
    final result = await ChefMapLocationPicker.show(context);
    if (!mounted || result == null) return;

    widget.onLocationSelected?.call(result.placeId, result.address);
    if (widget.onLocationSelected == null) {
      widget.controller.text = result.address;
      widget.onPlaceIdChanged(result.placeId);
    }
    setState(() => _mode = ChefLocationInputMode.map);
    widget.onModeChanged(ChefLocationInputMode.map);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _ModeChip(
              label: 'Enter address',
              isSelected: _mode == ChefLocationInputMode.search,
              onTap: () => _setMode(ChefLocationInputMode.search),
            ),
            10.sbW,
            _ModeChip(
              label: 'Pick on map',
              isSelected: _mode == ChefLocationInputMode.map,
              onTap: () {
                _setMode(ChefLocationInputMode.map);
                _openMapPicker();
              },
            ),
          ],
        ),
        12.sbH,
        if (_mode == ChefLocationInputMode.search)
          ChefLocationSearch(
            onLocationSelected: (placeId, location) {
              if (widget.onLocationSelected != null) {
                widget.onLocationSelected!(placeId, location);
              } else {
                widget.controller.text = location;
                widget.onPlaceIdChanged(placeId);
              }
            },
            controller: widget.controller,
            focusNode: widget.focusNode,
          )
        else ...[
          if (widget.controller.text.trim().isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.greyF4,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 22),
                  10.sbW,
                  Expanded(
                    child: Text(
                      widget.controller.text.trim(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const Text(
              'No location selected yet.',
              style: TextStyle(fontSize: 13, color: AppColors.grey8D),
            ),
          12.sbH,
          AppBtn.from(
            text: widget.controller.text.trim().isEmpty
                ? 'Open map'
                : 'Change on map',
            expand: true,
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.white,
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            bgColor: AppColors.black,
            onPressed: _openMapPicker,
          ),
        ],
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.black : AppColors.greyF4,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.white : AppColors.black,
          ),
        ),
      ),
    );
  }
}
