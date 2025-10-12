import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/address.dart';
import '../screens/location_picker_screen.dart';
import 'mini_map_widget.dart';

class LocationSelector extends StatelessWidget {
  final Address? selectedAddress;
  final Function(Address) onAddressSelected;
  final String hint;
  final bool isRequired;

  const LocationSelector({
    super.key,
    this.selectedAddress,
    required this.onAddressSelected,
    this.hint = 'Select delivery location',
    this.isRequired = true,
  });

  Future<void> _openLocationPicker(BuildContext context) async {
    LatLng? initialLocation;
    String? initialAddress;

    if (selectedAddress != null) {
      initialLocation = LatLng(
        selectedAddress!.latitude,
        selectedAddress!.longitude,
      );
      initialAddress = selectedAddress!.address;
    }

    final Address? result = await Navigator.push<Address>(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPickerScreen(
          initialLocation: initialLocation,
          initialAddress: initialAddress,
        ),
      ),
    );

    if (result != null) {
      onAddressSelected(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => _openLocationPicker(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: selectedAddress != null ? Colors.green : Colors.grey,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selectedAddress?.label ?? hint,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: selectedAddress != null
                                ? Colors.black87
                                : Colors.grey[600],
                          ),
                        ),
                        if (selectedAddress != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            selectedAddress!.address,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(Icons.edit_location, color: Colors.grey[400], size: 20),
                ],
              ),
            ),
          ),
          if (selectedAddress != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: MiniMapWidget(address: selectedAddress!, height: 120),
            ),
          ],
        ],
      ),
    );
  }
}
