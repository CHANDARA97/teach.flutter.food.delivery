import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/address.dart';

class MiniMapWidget extends StatefulWidget {
  final Address address;
  final double height;

  const MiniMapWidget({super.key, required this.address, this.height = 150});

  @override
  State<MiniMapWidget> createState() => _MiniMapWidgetState();
}

class _MiniMapWidgetState extends State<MiniMapWidget> {
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    final location = LatLng(widget.address.latitude, widget.address.longitude);

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      clipBehavior: Clip.antiAlias,
      child: GoogleMap(
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
        initialCameraPosition: CameraPosition(target: location, zoom: 15.0),
        markers: {
          Marker(
            markerId: const MarkerId('location'),
            position: location,
            infoWindow: InfoWindow(
              title: widget.address.label,
              snippet: widget.address.address,
            ),
          ),
        },
        zoomControlsEnabled: false,
        scrollGesturesEnabled: false,
        zoomGesturesEnabled: false,
        tiltGesturesEnabled: false,
        rotateGesturesEnabled: false,
        mapType: MapType.normal,
        compassEnabled: false,
        mapToolbarEnabled: false,
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
